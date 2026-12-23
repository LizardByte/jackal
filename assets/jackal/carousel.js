(() => {
  const reducedMotion = window.matchMedia('(prefers-reduced-motion: reduce)');

  function setupRotation(carousel, controls, advance) {
    const toggle = controls.querySelector('[data-carousel-interval]');
    if (!toggle) return;

    const delay = Number(toggle.dataset.carouselInterval) * 1000;
    const counter = controls.querySelector('[data-carousel-position]');
    let paused = reducedMotion.matches;
    let visible = false;
    let hovering = false;
    let timer;

    function schedule() {
      clearTimeout(timer);
      if (!paused && visible && !hovering && !document.hidden && !controls.hidden) {
        timer = setTimeout(advance, delay);
      }
    }

    function setPaused(value) {
      paused = value;
      toggle.setAttribute('aria-label', paused ? 'Play slideshow' : 'Pause slideshow');
      toggle.querySelector('[data-pause]').hidden = paused;
      toggle.querySelector('[data-play]').hidden = !paused;
      counter.setAttribute('aria-live', paused ? 'polite' : 'off');
      schedule();
    }

    setPaused(paused);
    toggle.addEventListener('click', () => setPaused(!paused));
    reducedMotion.addEventListener('change', () => {
      if (reducedMotion.matches) setPaused(true);
    });
    carousel.addEventListener('focusin', event => {
      if (!carousel.contains(event.relatedTarget) && event.target.matches(':focus-visible')) setPaused(true);
    });
    const track = carousel.querySelector('[data-carousel-track]');
    track.addEventListener('pointerenter', () => { hovering = true; schedule(); });
    track.addEventListener('pointerleave', () => { hovering = false; schedule(); });
    document.addEventListener('visibilitychange', schedule);
    new IntersectionObserver(([entry]) => {
      visible = entry.isIntersecting;
      schedule();
    }).observe(carousel);
    return schedule;
  }

  function setupCarousel(carousel) {
    const controls = carousel.querySelector('[data-carousel-controls]');
    if (!controls) return;

    const track = carousel.querySelector('[data-carousel-track]');
    const slides = track.children;
    const previous = controls.querySelector('[data-carousel-prev]');
    const next = controls.querySelector('[data-carousel-next]');
    const counter = controls.querySelector('[data-carousel-position]');
    let active = 0;
    const schedule = setupRotation(carousel, controls, () => reveal(active + 1));

    function showPosition(index) {
      active = index;
      counter.value = `${index + 1} / ${slides.length}`;
      schedule?.();
    }

    function reveal(position) {
      if (slides.length < 2) return;
      const index = (position + slides.length) % slides.length;
      showPosition(index);
      track.scrollTo({
        left: slides[index].offsetLeft - slides[0].offsetLeft,
        // Jump across the seam without scrolling past every intervening slide.
        behavior: reducedMotion.matches || index !== position ? 'instant' : 'smooth',
      });
    }

    function syncPosition() {
      if (slides.length < 2) return;
      const step = slides[1].offsetLeft - slides[0].offsetLeft;
      if (!step) return;

      showPosition(Math.min(slides.length - 1, Math.max(0, Math.round(track.scrollLeft / step))));
    }

    track.setAttribute('aria-label', carousel.dataset.carouselLabel);
    function refresh() {
      carousel.hidden = slides.length === 0;
      controls.hidden = slides.length < 2;
      track.tabIndex = controls.hidden ? -1 : 0;
      carousel.dataset.enhanced = 'true';
      if (slides.length) {
        track.scrollLeft = 0;
        showPosition(0);
      } else {
        schedule?.();
      }
    }

    refresh();
    if (Object.hasOwn(carousel.dataset, 'jackalCover')) {
      new MutationObserver(refresh).observe(track, { childList: true });
    }
    previous.addEventListener('click', () => reveal(active - 1));
    next.addEventListener('click', () => reveal(active + 1));
    track.addEventListener('scrollend', syncPosition);
    track.addEventListener('keydown', event => {
      const direction = getComputedStyle(track).direction === 'rtl' ? -1 : 1;
      const keys = { ArrowLeft: active - direction, ArrowRight: active + direction, Home: 0, End: slides.length - 1 };
      if (!Object.hasOwn(keys, event.key)) return;

      event.preventDefault();
      reveal(keys[event.key]);
    });
  }

  for (const carousel of document.querySelectorAll('[data-jackal-carousel]')) {
    setupCarousel(carousel);
  }
})();
