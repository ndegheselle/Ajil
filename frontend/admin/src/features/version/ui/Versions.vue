<script setup lang="ts">
import { useVersions } from '@features/version/composables/useVersions';

const { admin, api } = useVersions();
</script>

<template>
    <div class="flex flex-col px-2 text-xs text-sidebar-foreground/70">
        <span>{{ $t('version.admin', { version: admin ?? $t('version.unknown') }) }}</span>
        <span>{{ $t('version.api', { version: api ?? $t('version.unknown') }) }}</span>
    </div>
</template>
