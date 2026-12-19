<script setup lang="ts">
import { Badge } from '@chapelure/ui/shadcn/badge';
import { Tooltip, TooltipContent, TooltipTrigger } from '@chapelure/ui/shadcn/tooltip';
import { StepKind, stepNumber, type ActivityStepData } from '@features/activities/models/step';
import { FlagIcon, HammerIcon, PlayIcon } from 'lucide-vue-next';
import type { Component } from 'vue';

const { index, step } = defineProps<{
    index: number;
    step: ActivityStepData;
}>();

// The kind tells the set-up from the game at a glance, since all the steps share one list.
const KIND_ICONS: Record<StepKind, Component> = {
    [StepKind.PREPARE]: HammerIcon,
    [StepKind.CUSTOM]: PlayIcon,
    [StepKind.CONCLUSION]: FlagIcon,
};
</script>

<template>
    <div class="text-4xl font-thin text-muted-foreground/50 tabular-nums">{{ stepNumber(index) }}</div>
    <Tooltip>
        <TooltipTrigger as-child>
            <span class="text-muted-foreground" role="img" :aria-label="$t(`activities.steps.kind.${step.kind}`)">
                <component :is="KIND_ICONS[step.kind]" class="size-5" />
            </span>
        </TooltipTrigger>
        <TooltipContent>{{ $t(`activities.steps.kind.${step.kind}`) }}</TooltipContent>
    </Tooltip>
    <div class="flex-1">
        <b>{{ step.title || $t(`activities.steps.kind.${step.kind}`) }}</b>
        <span v-if="step.duration" class="ms-2 text-xs text-muted-foreground">{{ $t('activities.minutes', { minutes: step.duration }) }}</span>
        <p class="text-xs" v-html="step.description"></p>
        <div v-if="step.workshops.length" class="mt-1 flex flex-wrap gap-1">
            <Badge v-for="workshop in step.workshops" :key="workshop.id" variant="outline">{{ workshop.name }}</Badge>
        </div>
    </div>
</template>
