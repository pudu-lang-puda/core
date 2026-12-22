/* The edge host: the pages rendered for each request. A rendered page is a published shell with one slot. */
import program from "../.build/edge.wasm";
import catalogue from "../.build/catalogue.tsv";
import { render } from "./program.mjs";

const SLOT = "<div data-edge=\"\"></div>";
const entries = new Uint8Array(catalogue);
const shells = new Map();

/* The first runs are compiled as they go and cost several times the later ones. They happen while
 * the isolate starts, which has a time allowance of its own, and not in someone's request. */
for (const [route, text] of [["explore", "q=tensor"], ["explore", "q=tnesor"], ["missing", "/matmul"]]) render(program, entries, route, text);

/** A shell cut at its slot, with the headers it is published with, kept for the life of the isolate. */
async function shell(env, origin, path) {
  const held = shells.get(path);
  if (held !== undefined) return held;
  const found = await env.ASSETS.fetch(new URL(path, origin));
  const [before, after] = (await found.text()).split(SLOT);
  if (after === undefined) throw new Error(`${path} has no slot`);
  const headers = new Headers(found.headers);
  // These describe the shell, not the page it becomes.
  for (const name of ["ETag", "Content-Length", "Content-Encoding", "CF-Cache-Status"]) headers.delete(name);
  const cut = { before, after, headers };
  shells.set(path, cut);
  return cut;
}

async function rendered(env, url, route, text, path, caching) {
  const [{ status, markup }, { before, after, headers }] = [render(program, entries, route, text), await shell(env, url, path)];
  const page = new Response(before + markup + after, { status, headers });
  page.headers.set("Cache-Control", caching);
  return page;
}

function decoded(path) {
  try {
    return decodeURIComponent(path);
  } catch {
    return path;
  }
}

const explore = (env, url) => rendered(env, url, "explore", url.search.slice(1, 512), "/explore", "public, max-age=0, must-revalidate");
const missing = (env, url) => rendered(env, url, "missing", decoded(url.pathname).slice(0, 200), "/404", "no-store");

/** Addresses the program answers; any other that reaches it names no published file. */
const ROUTES = new Map([["/explore", explore]]);

export default {
  async fetch(request, env) {
    if (request.method !== "GET" && request.method !== "HEAD") return new Response("Method not allowed\n", { status: 405, headers: { Allow: "GET, HEAD" } });
    const url = new URL(request.url);
    const found = await (ROUTES.get(url.pathname) ?? missing)(env, url);
    return request.method === "HEAD" ? new Response(null, found) : found;
  },
};
