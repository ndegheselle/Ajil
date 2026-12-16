import type { FieldErrors } from "@chapelure/core";
import type { ActivityMaterialData } from "@features/activities/models/material";
import type { ActivityWorkshopData } from "@features/activities/models/workshop";
import {
    StepKind,
    type ActivityResourceData,
    type ActivityStepData,
    type ActivityTipData,
    type StepEndCriterion,
} from "@features/activities/models/step";

/**
 * The step seen from its author's side: the blank one offered on add, what the collection would
 * refuse in it, and its files. Its shape stays in `activities/model`.
 */

// ── The blank step ──────────────────────────────────────────────────────────────────────────

/**
 * A blank step, for the modal to fill in. Nothing is written until the activity is saved, so the
 * id is chosen here: the activity lists the step, and its files point at it, in that same save.
 */
export function createEmptyStep(id: string, activity: string, kind: StepKind = StepKind.CUSTOM): ActivityStepData {
    return {
        id,
        activity,
        kind,
        description: "",
        actions: [] as string[],
        advice: "",
        visual: "",
        visualUrl: "",
        visual_brief: "",
        end_criteria: [] as StepEndCriterion[],
        end_criteria_other: "",
        materials: [] as ActivityMaterialData[],
        resources: [] as ActivityResourceData[],
        tips: [] as ActivityTipData[],
        workshops: [] as ActivityWorkshopData[],
    } as ActivityStepData;
}

// ── The set-up ──────────────────────────────────────────────────────────────────────────────

/**
 * A step of the set-up, with its place among all the activity's steps — what its number reads.
 * It carries the step's id, so a list keys it as it would the step.
 */
export interface SetupStep {
    id: string;
    step: ActivityStepData;
    index: number;
}

/**
 * The set-up — the *Installation* the app shows: the steps preparing the game, in their order,
 * each with its place in the whole list, so the tab numbers them as the steps' panel does.
 */
export function setupStepsOf(steps: ActivityStepData[]): SetupStep[] {
    return steps
        .map((step, index) => ({ id: step.id, step, index }))
        .filter(({ step }) => step.kind === StepKind.PREPARE);
}

/**
 * The steps with `step` in them: in place of the one sharing its id, or added. A new step
 * preparing the game joins the set-up, after its last step — or first, when there is none, since
 * the set-up comes before the game; any other new step goes at the end.
 */
export function placeStep(steps: ActivityStepData[], step: ActivityStepData): ActivityStepData[] {
    if (steps.some(current => current.id === step.id))
        return steps.map(current => current.id === step.id ? step : current);
    if (step.kind !== StepKind.PREPARE)
        return [...steps, step];

    const lastSetup = steps.findLastIndex(current => current.kind === StepKind.PREPARE);
    return steps.toSpliced(lastSetup + 1, 0, step);
}

/**
 * What the collection would refuse in a step, keyed as its errors are. Checked as the modal
 * closes: a refusal at save time would point at the whole save rather than at the field.
 */
export function stepProblems(step: Pick<ActivityStepData, 'description'>): FieldErrors {
    return isBlankHtml(step.description) ? { description: { code: 'validation_required' } } : {};
}

/** Whether rich text holds no text: an editor emptied by hand leaves `<p></p>` behind. */
export function isBlankHtml(html: string | undefined): boolean {
    return !(html ?? "").replace(/<[^>]*>/g, "").replace(/&nbsp;/g, " ").trim();
}

// ── Its duration ────────────────────────────────────────────────────────────────────────────

export interface DurationParts {
    hours: number;
    minutes: number;
}

/** A duration in minutes, split for the hours and minutes inputs. */
export function splitDuration(duration: number | undefined): DurationParts {
    const total = duration || 0;
    return { hours: Math.floor(total / 60), minutes: total % 60 };
}

/**
 * The hours and minutes inputs, back in minutes. A cleared input counts as zero, and minutes past
 * 59 carry over — they come back split on the next read.
 */
export function joinDuration(hours: number | string, minutes: number | string): number {
    const total = (Number(hours) || 0) * 60 + (Number(minutes) || 0);
    return Math.max(total, 0);
}

// ── Its files ───────────────────────────────────────────────────────────────────────────────

/** How many files one step, or the activity's documents, may carry. The constraints line in the locales repeats it. */
export const MAX_STEP_RESOURCES = 10;

/** A stored or picked file, as the picker shows it: a step's resource or the activity's document. */
export type PickedFile = Pick<ActivityResourceData, 'id' | 'name' | 'url' | 'file'>;

/** What a picked file is stored against: the step it is a resource of, or the activity it is a document of. */
export type FileOwner = { step: string } | { activity: string };

/**
 * A picked file, as the record the activity's save will create for it. `url` previews it until
 * then; the stored file's own url replaces it on the next read.
 */
export function createPickedFile<T extends PickedFile>(id: string, owner: FileOwner, file: File, url: string): T {
    const picked = { id, ...owner, name: file.name, file, url };
    return picked as unknown as T;
}

/** File types accepted for a step resource or a document, in `<input accept>` syntax. */
export const ACCEPTED_RESOURCE_TYPES = '.png,.jpeg,.jpg,.pdf';

/** How a resource's tile shows it: as a thumbnail, as a document icon, or as any file. */
export type ResourcePreview = 'image' | 'pdf' | 'file';

const IMAGE_EXTENSIONS = new Set(['jpg', 'jpeg', 'png', 'gif', 'webp', 'avif', 'bmp']);

export function resourcePreviewOf(resource: Pick<PickedFile, 'url' | 'file'>): ResourcePreview {
    const extension = extensionOf(resource);
    if (IMAGE_EXTENSIONS.has(extension)) return 'image';
    if (extension === 'pdf') return 'pdf';
    return 'file';
}

// A picked file's preview url is a `blob:` with no extension, so its own name is read instead.
function extensionOf(resource: Pick<PickedFile, 'url' | 'file'>): string {
    const [path = ''] = (resource.file?.name ?? resource.url).split('?');
    return path.split('.').pop()?.toLowerCase() ?? '';
}

export interface AcceptedFiles {
    /** As many of the picked files as there was room for. */
    accepted: File[];
    /** How many did not fit. Zero when everything was taken. */
    rejected: number;
}

/**
 * Split a pick into what the step can still take and what it cannot — over the limit, the files
 * that fit are kept and the rest reported.
 *
 * Type and size are `<FilesInput>`'s to validate; only the step knows the count.
 */
export function filesWithinLimit(
    current: unknown[],
    picked: File[],
    max: number = MAX_STEP_RESOURCES,
): AcceptedFiles {
    const room = Math.max(max - current.length, 0);
    const accepted = picked.slice(0, room);

    return { accepted, rejected: picked.length - accepted.length };
}
