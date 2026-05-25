// Mayra University - small interactivity script

document.addEventListener('DOMContentLoaded', () => {
  const btn = document.getElementById('mobileMenuBtn');
  const menu = document.getElementById('mobileMenu');
  if (btn && menu) {
    btn.addEventListener('click', () => menu.classList.toggle('hidden'));
  }

  // Application form handler (admissions page)
  const applyForm = document.getElementById('applyForm');
  if (applyForm) {
    applyForm.addEventListener('submit', (e) => {
      e.preventDefault();
      const data = Object.fromEntries(new FormData(applyForm).entries());
      const success = document.getElementById('applySuccess');
      if (success) {
        success.classList.remove('hidden');
        success.querySelector('[data-name]').textContent = data.fullname || 'applicant';
        applyForm.reset();
        success.scrollIntoView({ behavior: 'smooth' });
      }
    });
  }

  // Contact form handler
  const contactForm = document.getElementById('contactForm');
  if (contactForm) {
    contactForm.addEventListener('submit', (e) => {
      e.preventDefault();
      const data = Object.fromEntries(new FormData(contactForm).entries());
      const success = document.getElementById('contactSuccess');
      if (success) {
        success.classList.remove('hidden');
        success.querySelector('[data-name]').textContent = data.name || 'there';
        contactForm.reset();
        success.scrollIntoView({ behavior: 'smooth' });
      }
    });
  }
});
