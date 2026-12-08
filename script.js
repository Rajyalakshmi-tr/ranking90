(() => {
  // 11 December 2026 at 11:00 AM India Standard Time (UTC+05:30)
  const launchAt = new Date("2026-12-11T11:00:00+05:30").getTime();
  const fields = ["days", "hours", "minutes", "seconds"];
  const message = document.getElementById("countdownMessage");

  function renderCountdown() {
    const diff = launchAt - Date.now();
    if (diff <= 0) {
      fields.forEach(id => {
        const el = document.getElementById(id);
        if (el) el.textContent = "00";
      });
      if (message) message.textContent = "TR GLOBAL RANKINGS OFFICIAL LAUNCH";
      return;
    }
    const parts = [
      Math.floor(diff / 86400000),
      Math.floor((diff % 86400000) / 3600000),
      Math.floor((diff % 3600000) / 60000),
      Math.floor((diff % 60000) / 1000)
    ];
    fields.forEach((id, i) => {
      const el = document.getElementById(id);
      if (el) el.textContent = String(parts[i]).padStart(2, "0");
    });
    if (message) message.textContent = "COUNTING DOWN TO OUR OFFICIAL LAUNCH";
  }

  renderCountdown();
  window.setInterval(renderCountdown, 1000);

  const button = document.getElementById("menuButton");
  const nav = document.getElementById("navigation");
  if (button && nav) {
    button.addEventListener("click", () => {
      const isOpen = nav.classList.toggle("open");
      button.setAttribute("aria-expanded", String(isOpen));
      button.setAttribute("aria-label", isOpen ? "Close menu" : "Open menu");
    });
    nav.querySelectorAll("a").forEach(link => link.addEventListener("click", () => {
      nav.classList.remove("open");
      button.setAttribute("aria-expanded", "false");
      button.setAttribute("aria-label", "Open menu");
    }));
  }
  const year = document.getElementById("year");
  if (year) year.textContent = new Date().getFullYear();
})();