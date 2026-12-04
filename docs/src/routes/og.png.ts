import { defineHandler } from "void";
import { OgImageResponse } from "void/image";
import { ogCard, ogOptions } from "../og/card.ts";

export const GET = defineHandler(() => new OgImageResponse(ogCard, ogOptions));
