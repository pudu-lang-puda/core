/* The search dialog. The field keeps the focus; arrows move through the matches a worker lists. */
const search = document.getElementById("search-dialog");
if (search?.showModal) {
  const field = one("#search-q", search);
  const kind = one("[name=kind]", search);
  const scopes = all(".scopes button", search);
  const answer = one(".search-answer", search);
  const start = one(".search-start", search);
  let worker;
  let turn = 0;
  let active = -1;

  /* The program and the catalogue are fetched when someone reaches for the search, not before. */
  const load = () => {
    if (worker) return;
    const [script, ...files] = search.dataset.load.split(" ");
    worker = new Worker(`${script}?${new URLSearchParams(files.map((file) => ["load", file]))}`, { type: "module" });
    worker.addEventListener("message", ({ data }) => data.turn === turn && show(data.markup));
  };

  const options = () => all("[role=option]", answer);
  const choose = (index, follow = true) => {
    const listed = options();
    active = listed.length === 0 ? -1 : (index + listed.length) % listed.length;
    listed.forEach((option, at) => option.setAttribute("aria-selected", String(at === active)));
    if (active < 0) return field.removeAttribute("aria-activedescendant");
    field.setAttribute("aria-activedescendant", listed[active].id);
    if (follow) listed[active].scrollIntoView({ block: "nearest" });
  };
  const show = (markup) => {
    answer.innerHTML = markup || "<p class=\"told\" role=\"status\">Press Enter to search.</p>";
    answer.hidden = false;
    answer.scrollTop = 0;
    start.hidden = true;
    open(field, options().length > 0);
    choose(0);
  };
  const clear = () => {
    turn += 1;
    answer.hidden = true;
    start.hidden = false;
    open(field, false);
    active = -1;
    field.removeAttribute("aria-activedescendant");
  };
  const begin = () => {
    if (search.open) return;
    load();
    search.showModal();
    field.select();
  };

  for (const button of all(".find-open")) {
    button.addEventListener("pointerenter", load);
    button.addEventListener("click", begin);
  }
  one(".search-close", search).addEventListener("click", () => search.close());
  /* A search field takes the first Escape to empty itself, so the dialog listens for it too. */
  search.addEventListener("keydown", (event) => {
    if (event.key !== "Escape") return;
    event.preventDefault();
    search.close();
  });
  search.addEventListener("click", ({ target }) => target === search && search.close());
  const ask = () => {
    const text = field.value.trim();
    if (text === "") return clear();
    turn += 1;
    worker.postMessage({ turn, text, kind: kind.value });
  };
  field.addEventListener("input", ask);
  for (const button of scopes) {
    button.addEventListener("click", () => {
      kind.value = button.dataset.kind;
      kind.disabled = kind.value === "";
      scopes.forEach((other) => other.setAttribute("aria-pressed", String(other === button)));
      ask();
    });
  }
  start.addEventListener("click", (event) => {
    const word = event.target.closest("[data-try]")?.dataset.try;
    if (!word || event.metaKey || event.ctrlKey) return;
    event.preventDefault();
    field.value = word;
    field.focus();
    ask();
  });
  answer.addEventListener("pointermove", ({ target }) => {
    const at = options().indexOf(target.closest("[role=option]"));
    if (at >= 0 && at !== active) choose(at, false);
  });
  field.addEventListener("keydown", (event) => {
    const step = { ArrowDown: 1, ArrowUp: -1 }[event.key];
    if (step && options().length > 0) {
      event.preventDefault();
      choose(active + step);
    } else if (event.key === "Enter" && active >= 0 && !answer.hidden) {
      event.preventDefault();
      options()[active].click();
    }
  });
  answer.addEventListener("click", ({ target }) => target.closest("a") && search.close());
  document.addEventListener("keydown", (event) => {
    const typing = event.target.closest?.("input, textarea, select, [contenteditable]");
    const called = (event.key === "k" && (event.metaKey || event.ctrlKey)) || (event.key === "/" && !typing && !event.metaKey && !event.ctrlKey && !event.altKey);
    if (!called) return;
    event.preventDefault();
    begin();
  });
}
