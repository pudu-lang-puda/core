/* Answers the search dialog away from the page's own thread. It follows edge/program.mjs in one file. */
const [programUrl, catalogueUrl] = new URL(self.location).searchParams.getAll("load");
const loaded = Promise.all([
  WebAssembly.compileStreaming(fetch(programUrl)),
  fetch(catalogueUrl).then((answer) => answer.arrayBuffer()).then((held) => new Uint8Array(held)),
]);

self.addEventListener("message", async ({ data: { turn, text, kind } }) => {
  try {
    const [program, catalogue] = await loaded;
    self.postMessage({ turn, markup: render(program, catalogue, "suggest", new URLSearchParams({ q: text, kind }).toString()).markup });
  } catch {
    self.postMessage({ turn, markup: "" });
  }
});
