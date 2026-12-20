import { keepPreviousData, useQuery } from '@tanstack/react-query';
import { api } from '@/api/client';

export const TYPE_LABELS: Record<string, string> = {
  AIS: 'Input supplier',
  FSP: 'Financial service provider',
  BANK: 'Bank',
  COMMODITY_TRADER: 'Commodity trader',
  FARM: 'Farm',
  FOOD_PROCESSOR: 'Food processor',
  SCHEME_OPERATOR: 'Scheme operator',
  TRANSPORTER: 'Transporter',
  DISTRIBUTOR: 'Distributor',
  AGRO_DEALER: 'SME retailer',
  ADVISOR: 'Technical advisor',
  ASSOCIATION: 'Association',
  COOP: 'Co-operative',
  GENERIC: 'Generic organisation',
  UNKNOWN: 'Unknown',
};
export const typeLabel = (t?: string) => (t ? TYPE_LABELS[t] ?? t : '–');

export interface OrgRow {
  id: number;
  name: string;
  code?: string;
  type?: string;
  contact?: string;
  town?: string;
  district?: string;
  locations: number;
  farmers: number;
  onboarded?: string;
  active: boolean;
}

export interface Page<T> {
  total: number;
  offset: number;
  limit: number;
  rows: T[];
}

export interface ListParams {
  search?: string;
  type?: string;
  district?: string;
  status?: string;
  offset: number;
  limit: number;
}

export interface Summary {
  organizations: number;
  active: number;
  onboardedThisYear: number;
  locations: number;
  affiliatedFarmers: number;
  byType: { key: string; count: number }[];
  byDistrict: { key: string; count: number }[];
  onboardedByMonth: { key: string; count: number }[];
  recent: OrgRow[];
}

export interface OrgRecord {
  id: number;
  name: string;
  shortName?: string;
  code?: string;
  type?: string;
  description?: string;
  contact?: string;
  contactPhone?: string;
  contactEmail?: string;
  companyRegistration?: string;
  town?: string;
  district?: string;
  onboarded?: string;
  active: boolean;
  figures: { locations: number; farmers: number; schemesOwned: number; sales: number; salesValue: number; lastSale?: string; produceBought: number };
}

export interface Location { id: number; name: string; type?: string; town?: string; district?: string; street?: string; active: boolean }
export interface Member { id: number; name: string; nrc?: string; gender?: string; town?: string; since?: string; active: boolean }
export interface SchemeOwned { id: number; name: string; code?: string; farmers: number; active: boolean; created?: string }
export interface Linkage {
  /** FROM_CONTRACTOR: the partner supplies this organisation. TO_CLIENT: this organisation supplies the partner. */
  direction: 'FROM_CONTRACTOR' | 'TO_CLIENT';
  partnerId: number;
  partner: string;
  partnerType?: string;
  contractType: string;
  contracts: number;
  current: number;
  value: number;
  latest?: string;
  /** Newest contracts on this linkage (at most three), for the map's arrow labels. */
  latestContracts: { id: number; number: string; current: boolean }[];
}
export interface Sale { id: number; date?: string; outlet?: string; farmerId?: number; farmer?: string; items: number; total: number; status?: string }

const BASE = '/organizations';

function query(params: Record<string, string | number | undefined>) {
  const q = new URLSearchParams();
  for (const [k, v] of Object.entries(params)) if (v !== undefined && v !== '') q.set(k, String(v));
  return q.toString();
}

export const useOrgList = (params: ListParams) =>
  useQuery({ queryKey: ['organizations', params], queryFn: () => api.get<Page<OrgRow>>(`${BASE}?${query({ ...params })}`), placeholderData: keepPreviousData });
export const useOptions = () =>
  useQuery({ queryKey: ['organizations', 'options'], queryFn: () => api.get<{ types: string[]; districts: string[] }>(`${BASE}/options`), staleTime: 10 * 60 * 1000 });
export const useSummary = () =>
  useQuery({ queryKey: ['organizations', 'summary'], queryFn: () => api.get<Summary>(`${BASE}/summary`) });
export const useOrg = (id: number | undefined) =>
  useQuery({ queryKey: ['organizations', id], queryFn: () => api.get<OrgRecord>(`${BASE}/${id}`), enabled: id !== undefined });
export const useLocations = (id: number) =>
  useQuery({ queryKey: ['organizations', id, 'locations'], queryFn: () => api.get<Location[]>(`${BASE}/${id}/locations`) });
export const useMembers = (id: number, search: string, offset: number) =>
  useQuery({ queryKey: ['organizations', id, 'farmers', search, offset], queryFn: () => api.get<Page<Member>>(`${BASE}/${id}/farmers?${query({ search, offset, limit: 100 })}`), placeholderData: keepPreviousData });
export const useSchemes = (id: number) =>
  useQuery({ queryKey: ['organizations', id, 'schemes'], queryFn: () => api.get<SchemeOwned[]>(`${BASE}/${id}/schemes`) });
export const useSales = (id: number) =>
  useQuery({ queryKey: ['organizations', id, 'sales'], queryFn: () => api.get<Sale[]>(`${BASE}/${id}/sales`) });
export const useLinkages = (id: number) =>
  useQuery({ queryKey: ['organizations', id, 'linkages'], queryFn: () => api.get<Linkage[]>(`${BASE}/${id}/linkages`) });
