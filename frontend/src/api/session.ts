import { useQuery } from '@tanstack/react-query';
import { api } from './client';

export interface Session {
  userId: number;
  userName: string;
  fullName: string;
  organizationId: number;
  organizationName: string;
  roleName: string;
}

/** The signed-in user, from the console session (step 0.3 adds GET /api/session). */
export function useSession() {
  return useQuery({
    queryKey: ['session'],
    queryFn: () => api.get<Session>('/session'),
    retry: false,
    staleTime: 5 * 60 * 1000,
  });
}
