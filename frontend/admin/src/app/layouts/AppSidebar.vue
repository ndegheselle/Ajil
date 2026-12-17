<script setup lang="ts">
import {
    Sidebar,
    SidebarContent,
    SidebarFooter,
    SidebarGroup,
    SidebarGroupLabel,
    SidebarHeader,
    SidebarMenu,
    SidebarMenuButton,
    SidebarMenuItem,
    useSidebar,
} from '@chapelure/ui/shadcn/sidebar';
import { routesNames as authoringRoutesNames } from '@features/activities-authoring/routes';
import { routesNames as catalogueRoutesNames } from '@features/catalogue-authoring/routes';
import { useAuth } from '@features/user/composables/useAuth';
import Versions from '@features/version/ui/Versions.vue';
import { Role } from '@features/user/models/user';
import { LibraryBigIcon, PencilLineIcon } from 'lucide-vue-next';
import { watch } from 'vue';
import { useRoute } from 'vue-router';

const { hasRole } = useAuth();

// On a phone the menu covers the page: once a link is followed, the page it opened is shown.
const { setOpenMobile } = useSidebar();
const route = useRoute();
watch(() => route.fullPath, () => setOpenMobile(false));

/** A link's look while its route is the current one, as shadcn marks an active menu button. */
const activeClass = 'bg-sidebar-accent font-medium text-sidebar-accent-foreground';
</script>

<template>
    <Sidebar collapsible="icon">
        <SidebarHeader>
            <SidebarMenu>
                <SidebarMenuItem>
                    <SidebarMenuButton size="lg" as-child>
                        <RouterLink :to="{ name: authoringRoutesNames.all }">
                            <img class="size-8 rounded-md" src="https://placeholder.pagebee.io/api/plain/32/32" alt="" />
                            <span class="font-semibold">Aventurette</span>
                        </RouterLink>
                    </SidebarMenuButton>
                </SidebarMenuItem>
            </SidebarMenu>
        </SidebarHeader>
        <SidebarContent>
            <SidebarGroup v-if="hasRole(Role.ADMIN)">
                <SidebarGroupLabel>{{ $t('admin.title') }}</SidebarGroupLabel>
                <SidebarMenu>
                    <SidebarMenuItem>
                        <SidebarMenuButton as-child :tooltip="$t('activities.authoring.title')">
                            <RouterLink :to="{ name: authoringRoutesNames.all }" :active-class="activeClass">
                                <PencilLineIcon />
                                <span>{{ $t('activities.authoring.title') }}</span>
                            </RouterLink>
                        </SidebarMenuButton>
                    </SidebarMenuItem>
                    <SidebarMenuItem>
                        <SidebarMenuButton as-child :tooltip="$t('catalogue.title')">
                            <RouterLink :to="{ name: catalogueRoutesNames.materials }" :active-class="activeClass">
                                <LibraryBigIcon />
                                <span>{{ $t('catalogue.title') }}</span>
                            </RouterLink>
                        </SidebarMenuButton>
                    </SidebarMenuItem>
                </SidebarMenu>
            </SidebarGroup>
        </SidebarContent>
        <!-- Hidden while the menu is folded to its icons: there is no room for it. -->
        <SidebarFooter class="group-data-[collapsible=icon]:hidden">
            <Versions />
        </SidebarFooter>
    </Sidebar>
</template>
