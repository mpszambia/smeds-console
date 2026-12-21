import { keepPreviousData, useQuery } from '@tanstack/react-query';
import { api } from '@/api/client';

export type Kind = 'credit' | 'input-purchase' | 'input-allocation' | 'commodity-purchase' | 'out-grower' | 'contributions';

export const KIND_LABELS: Record<Kind, string> = {
  'input-purchase': 'Input purchase',
  'input-allocation': 'Input allocation',
  'commodity-purchase': 'Commodity purchase',
  credit: 'Credit',
  'out-grower': 'Out-grower',
  contributions: 'Farmer contributions',
};

export interface SchemeRow {
  id: number;
  name: string;
  code?: string;
  type?: string;
  kinds: Kind[];
  ownerId: number;
  owner?: string;
  farmers: number;
  capital: number;
  active: boolean;
  created?: string;
}

export interface Page<T> {
  total: number;
  offset: number;
  limit: number;
  rows: T[];
}

export interface ListParams {
  search?: string;
  kind?: string;
  owner?: string;
  status?: string;
  offset: number;
  limit: number;
}

export interface Summary {
  schemes: number;
  active: number;
  farmersEnrolled: number;
  enrolmentsThisYear: number;
  capital: number;
  byKind: { label: string; count: number; key: string }[];
  byOwner: { label: string; count: number; key?: string }[];
  enrolmentsByMonth: { month: string; count: number }[];
  largest: SchemeRow[];
}

export interface SchemeRecord {
  id: number;
  name: string;
  code?: string;
  type?: string;
  kinds: Kind[];
  ownerId: number;
  owner?: string;
  ownerType?: string;
  capital: number;
  creditAmount: number;
  farmerVisibility?: string;
  autoGeneratePaymentVoucher: boolean;
  active: boolean;
  created?: string;
  figures: {
    farmers: number;
    locations: number;
    inputs: number;
    commodities: number;
    commodityPurchases: number;
    commodityPurchasesValue: number;
    lastCommodityPurchase?: string;
  };
}

export interface SchemeFarmer {
  id: number;
  name: string;
  gender?: string;
  nrc?: string;
  town?: string;
  district?: string;
  enrolled?: string;
  active: boolean;
}

export interface SchemeLocation {
  id: number;
  name: string;
  type?: string;
  organization?: string;
  town?: string;
  active: boolean;
  added?: string;
}

export interface SchemeInput {
  id: number;
  inputId: number;
  name?: string;
  allocation: number;
  cost: number;
  active: boolean;
  added?: string;
}

export interface SchemeCommodity {
  id: number;
  commodityId: number;
  name?: string;
  price: number;
  active: boolean;
  added?: string;
}

const BASE = '/schemes';

function query(params: Record<string, string | number | undefined>) {
  const q = new URLSearchParams();
  for (const [k, v] of Object.entries(params)) if (v !== undefined && v !== '') q.set(k, String(v));
  return q.toString();
}

export const useSchemeList = (params: ListParams) =>
  useQuery({ queryKey: ['schemes', params], queryFn: () => api.get<Page<SchemeRow>>(`${BASE}?${query({ ...params })}`), placeholderData: keepPreviousData });

export const useOwners = () =>
  useQuery({ queryKey: ['schemes', 'owners'], queryFn: () => api.get<{ id: number; name: string }[]>(`${BASE}/owners`), staleTime: 10 * 60 * 1000 });

export const useSummary = () =>
  useQuery({ queryKey: ['schemes', 'summary'], queryFn: () => api.get<Summary>(`${BASE}/summary`) });

export const useScheme = (id: number | undefined) =>
  useQuery({ queryKey: ['schemes', id], queryFn: () => api.get<SchemeRecord>(`${BASE}/${id}`), enabled: id !== undefined });

export const useSchemeFarmers = (id: number, search: string, offset: number) =>
  useQuery({
    queryKey: ['schemes', id, 'farmers', search, offset],
    queryFn: () => api.get<Page<SchemeFarmer>>(`${BASE}/${id}/farmers?${query({ search, offset, limit: 100 })}`),
    placeholderData: keepPreviousData,
  });

export const useLocations = (id: number) =>
  useQuery({ queryKey: ['schemes', id, 'locations'], queryFn: () => api.get<SchemeLocation[]>(`${BASE}/${id}/locations`) });
export const useInputs = (id: number) =>
  useQuery({ queryKey: ['schemes', id, 'inputs'], queryFn: () => api.get<SchemeInput[]>(`${BASE}/${id}/inputs`) });
export const useCommodities = (id: number) =>
  useQuery({ queryKey: ['schemes', id, 'commodities'], queryFn: () => api.get<SchemeCommodity[]>(`${BASE}/${id}/commodities`) });

export interface Participant {
  contractId: number; contractNumber?: string; contractType?: string; contractorId?: number; contractor?: string;
  contractorType?: string; clientId?: number; client?: string; onScheme: boolean; since?: string;
}
export interface ConfigOption { configId: number; name: string; label: string; description?: string; enabled: boolean; since?: string }

export const useParticipants = (id: number) =>
  useQuery({ queryKey: ['schemes', id, 'participants'], queryFn: () => api.get<Participant[]>(`/schemes/${id}/participants`) });
export const useConfiguration = (id: number) =>
  useQuery({ queryKey: ['schemes', id, 'configuration'], queryFn: () => api.get<ConfigOption[]>(`/schemes/${id}/configuration`) });
