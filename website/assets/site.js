/* What the pages do in a browser. Every page can be read and followed without it. */
const one = (selector, within = document) => within.querySelector(selector);
const all = (selector, within = document) => [...within.querySelectorAll(selector)];
const isOpen = (button) => button.getAttribute("aria-expanded") === "true";
const open = (button, state) => button.setAttribute("aria-expanded", String(state));

/* The build writes its own year; the calendar decides. */
for (const year of all("time[data-year]")) {
  const now = String(new Date().getFullYear());
  year.dateTime = now;
  year.textContent = now;
}

/* Menus: one open at a time, closed by Escape or by leaving. */
const menus = all(".menu > button");
const closeMenus = (except) => menus.forEach((button) => button !== except && open(button, false));
for (const button of menus) {
  button.addEventListener("click", () => {
    closeMenus(button);
    open(button, !isOpen(button));
  });
}
const leave = ({ target }) => closeMenus(target.closest?.(".menu")?.querySelector("button"));
document.addEventListener("click", leave);
document.addEventListener("focusin", leave);

/* Panels a narrow window hides behind a button. */
const panels = all("button[data-panel]").map((button) => [button, document.getElementById(button.dataset.panel)]);
for (const [button, panel] of panels) {
  button.addEventListener("click", () => {
    open(button, panel.classList.toggle("open"));
    one("[aria-current]", panel)?.scrollIntoView({ block: "center" });
  });
}

document.addEventListener("keydown", ({ key }) => {
  if (key !== "Escape") return;
  menus.find(isOpen)?.focus();
  closeMenus();
  for (const [button, panel] of panels) {
    if (!panel.classList.contains("open")) continue;
    panel.classList.remove("open");
    open(button, false);
    button.focus();
  }
});

one(".theme")?.addEventListener("click", () => {
  const theme = document.documentElement.dataset.theme === "dark" ? "light" : "dark";
  document.documentElement.dataset.theme = theme;
  try {
    localStorage.setItem("theme", theme);
  } catch {
    /* Without storage the choice lasts for this page. */
  }
});

/* Contents: the current entry in view, and a filter over the names. */
const contents = one(".contents");
if (contents) {
  const current = one("a[aria-current]", contents);
  const list = one(":scope > ul", contents);
  if (current) list.scrollTop = current.offsetTop - list.offsetTop - list.clientHeight / 2;
  const box = one(".contents-filter", contents);
  const field = one("input", box);
  const clear = one("button", box);
  const names = all("li a", contents);
  const groups = all("details", contents).map((group) => [group, group.open]);
  const filter = () => {
    const words = field.value.toLowerCase().split(/\s+/).filter(Boolean);
    const typed = words.length > 0;
    for (const item of all("li", contents)) {
      const text = item.textContent.toLowerCase();
      item.hidden = !words.every((word) => text.includes(word));
    }
    for (const [group, wasOpen] of groups) group.open = typed || wasOpen;
    const left = names.filter((name) => !name.closest("li[hidden]")).length;
    clear.hidden = !typed;
    one("[role=status]", box).textContent = !typed ? "" : left === 0 ? "No name matches" : `${left} of ${names.length}`;
    if (!window.Highlight) return;
    CSS.highlights.set("filter", new Highlight(...names.flatMap((name) => words.flatMap((word) => {
      const text = name.firstChild;
      const at = text?.nodeType === Node.TEXT_NODE ? text.data.toLowerCase().indexOf(word) : -1;
      return at < 0 ? [] : [new StaticRange({ startContainer: text, startOffset: at, endContainer: text, endOffset: at + word.length })];
    }))));
  };
  box.hidden = false;
  field.addEventListener("input", filter);
  field.addEventListener("keydown", (event) => {
    if (event.key !== "Escape" || field.value === "") return;
    event.stopPropagation();
    field.value = "";
    filter();
  });
  clear.addEventListener("click", () => {
    field.value = "";
    filter();
    field.focus();
  });
}

/* The section being read, marked in the list of sections. */
const links = new Map(all(".sections a").map((link) => [decodeURIComponent(link.hash.slice(1)), link]));
if (links.size > 0) {
  const watcher = new IntersectionObserver((seen) => {
    const entry = seen.find(({ isIntersecting }) => isIntersecting);
    if (!entry) return;
    for (const link of links.values()) link.removeAttribute("aria-current");
    links.get(entry.target.id).setAttribute("aria-current", "true");
  }, { rootMargin: "-80px 0px -70% 0px" });
  for (const id of links.keys()) {
    const heading = document.getElementById(id);
    if (heading) watcher.observe(heading);
  }
}

for (const button of all(".code-block .copy")) {
  button.addEventListener("click", async () => {
    await navigator.clipboard.writeText(one("pre", button.closest(".code-block")).innerText);
    button.textContent = "Copied";
    setTimeout(() => { button.textContent = "Copy"; }, 1500);
  });
}

/* A page that takes its time shows that it is on its way: a line grows along the top edge. */
const leaving = (state) => document.documentElement.toggleAttribute("data-leaving", state);
document.addEventListener("click", (event) => {
  const link = event.target.closest?.("a[href]");
  if (!link || event.defaultPrevented || event.button !== 0 || event.metaKey || event.ctrlKey || event.shiftKey || event.altKey || link.target || link.download) return;
  if (link.origin === location.origin && (link.pathname !== location.pathname || link.search !== location.search)) leaving(true);
});
document.addEventListener("submit", (event) => event.defaultPrevented || leaving(true));
addEventListener("pageshow", () => leaving(false));

/* The way back up appears once the opening is out of sight. */
const upward = one(".to-top");
if (upward) {
  let waiting = false;
  const place = () => {
    waiting = false;
    upward.classList.toggle("is-shown", scrollY > innerHeight);
  };
  addEventListener("scroll", () => {
    if (waiting) return;
    waiting = true;
    requestAnimationFrame(place);
  }, { passive: true });
}
