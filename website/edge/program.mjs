/* Runs Edge.pudu, compiled to WebAssembly, for one request.
 *
 * The edge host and the search dialog's worker share this file, so both give the same answer.
 * Every run gets an instance of its own: nothing one request leaves behind can reach another. */
const OUT = 1;
const encoder = new TextEncoder();

/** Copies bytes into the instance and answers where they are. The memory may grow, so it is read after. */
function placed({ edge_reserve, memory }, bytes) {
  const at = edge_reserve(bytes.length);
  new Uint8Array(memory.buffer, at, bytes.length).set(bytes);
  return at;
}

/** The program's answer to a route and its text: an HTTP status and markup. */
export function render(program, catalogue, route, text) {
  // A tab or a line break would end the field it sits in.
  const request = encoder.encode(`${route}\t${text.replace(/[\t\r\n]/g, " ")}\n`);
  const written = [];
  const { exports } = new WebAssembly.Instance(program, {
    edge: {
      write(descriptor, from, count) {
        if (descriptor === OUT) written.push(new Uint8Array(exports.memory.buffer, from, count).slice());
      },
    },
  });
  const failed = exports.edge_render(placed(exports, request), request.length, placed(exports, catalogue), catalogue.length);
  if (failed !== 0) throw new Error(`the program answered ${failed} to ${route}`);

  const decoder = new TextDecoder();
  const output = written.map((piece) => decoder.decode(piece, { stream: true })).join("");
  const line = output.indexOf("\n");
  return { status: Number(output.slice(0, line)), markup: output.slice(line + 1) };
}
