import { html } from "void/html";
import type { DefaultImageRenderer, OgImageResponseOptions } from "void/image";
// Inter 4.1 variable (wght + opsz), subset to Basic Latin. Bundled so rendering
// never depends on a font CDN; Inter is the open counterpart of SF Pro, which
// the site's -apple-system stack resolves to on macOS.
import interDataUrl from "./InterVariable-latin.woff2?inline";

const inter = Uint8Array.from(atob(interDataUrl.slice(interDataUrl.indexOf(",") + 1)), (c) =>
  c.charCodeAt(0),
);

export const ogOptions: OgImageResponseOptions<DefaultImageRenderer, "Inter"> = {
  fonts: [{ name: "Inter", data: inter }],
  font: ["Inter", "sans-serif"],
};

// The six blades of the Nix snowflake, in the coordinate space of its 501.5625 viewBox.
const snowflake = (id: string) => html`
  <g transform="translate(-156.41121, 933.30685)">
    <g transform="matrix(0.99994059,0,0,0.99994059,-0.06321798,33.188377)">
      <path
        id="${id}"
        d="m 309.54892,-710.38827 122.19683,211.67512 -56.15706,0.5268 -32.6236,-56.8692 -32.85645,56.5653 -27.90237,-0.011 -14.29086,-24.6896 46.81047,-80.4901 -33.22946,-57.8257 z"
      />
      <use href="#${id}" transform="rotate(60, 407.11155, -715.78724)" />
      <use href="#${id}" transform="rotate(120, 407.33916, -716.08356)" />
      <use href="#${id}" transform="rotate(180, 407.41868, -715.7565)" />
      <use href="#${id}" transform="rotate(-120, 407.28823, -715.86995)" />
      <use href="#${id}" transform="rotate(-60, 407.31177, -715.70016)" />
    </g>
  </g>
`;

const grid = (from: number, to: number) =>
  Array.from({ length: (to - from) / 40 + 1 }, (_, i) => from + i * 40);

export const ogCard = html`
  <svg
    xmlns="http://www.w3.org/2000/svg"
    viewBox="0 0 1200 630"
    width="1200"
    height="630"
    style="display: block; font-family: Inter, sans-serif"
  >
    <defs>
      <linearGradient id="bg" x1="0" y1="0" x2="1" y2="1">
        <stop offset="0" stop-color="#08080a" />
        <stop offset="1" stop-color="#16161a" />
      </linearGradient>
    </defs>

    <rect width="1200" height="630" fill="url(#bg)" />

    <g fill="rgba(255,255,255,0.05)">
      ${grid(40, 600).map((cy) =>
        grid(40, 1160).map((cx) => html`<circle cx="${cx}" cy="${cy}" r="1.2" />`),
      )}
    </g>

    <g transform="translate(1020, 500)" fill="rgba(255,255,255,0.10)" opacity="0.9">
      <g transform="scale(1.4)">${snowflake("blade")}</g>
    </g>

    <!-- Tracking and the light weight are tuned so Inter covers the same width and ink as SF Pro did. -->
    <text x="80" y="320" fill="#f7f7f8" font-size="100" font-weight="600" letter-spacing="-4.15">
      <tspan fill="rgba(255,255,255,0.55)" font-weight="320">naitokosuke</tspan
      ><tspan fill="rgba(255,255,255,0.3)" font-weight="200">/</tspan>dotfiles
    </text>

    <text
      x="80"
      y="440"
      fill="rgba(255,255,255,0.85)"
      font-size="56"
      font-weight="500"
      letter-spacing="-1"
    >
      Nix
    </text>
    <svg x="195" y="378" width="76" height="76" viewBox="0 0 501.56251 501.56249">
      <g fill="rgba(255,255,255,0.85)">${snowflake("blade-mark")}</g>
    </svg>
  </svg>
`;
