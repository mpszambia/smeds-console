import { useQuery } from '@tanstack/react-query';
import { api } from './client';

export interface MenuApplication {
  id: number;
  code: string;
  name: string;
  description?: string;
  icon?: string;
  displayOrder: number;
  home: boolean;
  /** Address of the legacy JSP screen, opened inside the new shell until the application is ported. */
  legacyUrl?: string;
  uiTarget: 'react' | 'legacy';
  /** Sidebar heading (step 0.6 adds module_applications.menuGroup). */
  group?: string;
}

export interface MenuModule {
  code: string;
  name: string;
  shortName: string;
  applications: MenuApplication[];
}

/** Modules and applications the signed-in user may open (GET /api/menu). */
export function useMenu() {
  return useQuery({
    queryKey: ['menu'],
    queryFn: () => api.get<MenuModule[]>('/menu'),
    staleTime: 5 * 60 * 1000,
  });
}
