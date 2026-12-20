import { defineHandler } from "void";
import { type DefaultImageRenderer, OgImageResponse } from "void/image";
import { ogCard, ogOptions } from "../og/card.ts";

// The renderer cannot be inferred from the shared options, so it is passed explicitly.
export const GET = defineHandler(
  () => new OgImageResponse<DefaultImageRenderer, "Inter">(ogCard, ogOptions),
);
