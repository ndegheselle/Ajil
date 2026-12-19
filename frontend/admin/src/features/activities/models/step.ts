import {
    ActivitiesStepsKindOptions,
    type ActivitiesStepsResponse,
    type CatalogTipsResponse,
} from "@/backend/schema.g";
import type { Entity } from "@chapelure/core";
import type { ActivityFileData } from "@features/activities/models/file";
import type { ActivityMaterialData } from "@features/activities/models/material";
import type { ActivityWorkshopData } from "@features/activities/models/workshop";

// ── The step ────────────────────────────────────────────────────────────────────────────────

/**
 * One step of the activity: what the animator does, and how long it takes. `materials` and
 * `workshops` are the activity's own, recalled here; `tips` are the catalogue's, linked.
 *
 * `visual_brief` describes the step's picture, and `visual` is the stored one: `visualUrl` reads
 * it, `visualFile` uploads a new one with the save. `advice` is written for this activity, where
 * `tips` are the catalogue's.
 */
export type ActivityStepData = Entity<ActivitiesStepsResponse, {
    /** What the leader does in the step, in order: plain text, one action each. The guided mode lists them to tick. */
    actions: string[];
    materials: ActivityMaterialData[];
    /** Its files: the activity's files that name this step. */
    resources: ActivityFileData[];
    tips: ActivityTipData[];
    /** The stations the step runs at, which the guided mode lets each animator open. */
    workshops: ActivityWorkshopData[];
    /** Where the stored picture can be read. Empty when there is none. */
    visualUrl: string;
    /** A picture on its way up, which replaces `visual` when the activity is saved. */
    visualFile?: File;
}>;

export const StepKind = ActivitiesStepsKindOptions;
export type StepKind = ActivitiesStepsKindOptions;

/** The steps in the order the activity runs them. */
export function inStepOrder<T extends Pick<ActivityStepData, 'order'>>(steps: T[]): T[] {
    return steps.toSorted((a, b) => (a.order ?? 0) - (b.order ?? 0));
}

/** A step's position as the list shows it: `01`, `02`… from its zero-based index. */
export function stepNumber(index: number): string {
    return String(index + 1).padStart(2, '0');
}

// ── Its tips ────────────────────────────────────────────────────────────────────────────────

/**
 * A piece of advice for running a step. Tips are a catalogue every step draws from, as safety
 * instructions are for activities: a step links the ones it gives, it never writes them.
 */
export type ActivityTipData = Entity<CatalogTipsResponse>;
