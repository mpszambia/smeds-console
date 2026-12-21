import { keepPreviousData, useQuery } from '@tanstack/react-query';
import { api } from '@/api/client';

export interface FarmerRow {
  id: number;
  name: string;
  gender?: string;
  nrc?: string;
  phone?: string;
  organization?: string;
  registeredAt?: string;
  town?: string;
  district?: string;
  registered?: string;
  active: boolean;
  verified: boolean;
}

export interface Page<T> {
  total: number;
  offset: number;
  limit: number;
  rows: T[];
}

export interface ListParams {
  search?: string;
  district?: string;
  gender?: string;
  status?: string;
  verified?: string;
  offset: number;
  limit: number;
}

export interface Summary {
  registered: number;
  active: number;
  registeredThisYear: number;
  withCards: number;
  buyersLast90Days: number;
  byGender: { label: string; count: number }[];
  byProvince: { label: string; count: number }[];
  byDistrict: { label: string; count: number }[];
  registrationsByMonth: { month: string; count: number }[];
  recentlyRegistered: FarmerRow[];
}

export interface FarmerRecord {
  id: number;
  salutation?: string;
  firstName?: string;
  lastName?: string;
  name: string;
  gender?: string;
  nrc?: string;
  dateOfBirth?: string;
  email?: string;
  address?: string;
  town?: string;
  district?: string;
  province?: string;
  registeredAt?: string;
  registered?: string;
  active: boolean;
  phones: { id: number; number: string; primary: boolean; active: boolean; added?: string }[];
  organizations: { organizationId: number; name: string; type?: string; active: boolean; since?: string }[];
  figures: {
    schemes: number;
    cards: number;
    purchases: number;
    purchasesValue: number;
    lastPurchase?: string;
    sales: number;
    salesValue: number;
    lastSale?: string;
  };
  townId?: number | null;
  registrationLocationId?: number | null;
  coopId?: string | null;
  verified: boolean;
  fingerprints: number;
  verifiedOn?: string | null;
}

export interface Purchase {
  id: number;
  date?: string;
  outlet?: string;
  retailerId?: number;
  retailer?: string;
  total: number;
  status?: string;
  items: number;
}

export interface Sale {
  id: number;
  date?: string;
  commodity?: string;
  quantity: number;
  uom?: string;
  price: number;
  value: number;
  buyingPoint?: string;
  buyer?: string;
  status?: string;
}

export interface SchemeMembership {
  schemeId: number;
  name: string;
  code?: string;
  owner?: string;
  capital: number;
  joined?: string;
}

export interface Card {
  id: number;
  number?: string;
  district?: string;
  issued: boolean;
  storage?: string;
  active: boolean;
  valid: boolean;
  personalData: boolean;
  financialData: boolean;
  created?: string;
}

export interface Asset {
  id: number;
  type?: string;
  reference?: string;
  units: number;
  location?: string;
  registered?: string;
}

const BASE = '/farmers';

function query(params: ListParams) {
  const q = new URLSearchParams();
  for (const k of ['search', 'district', 'gender', 'status', 'verified'] as const) {
    if (params[k]) q.set(k, params[k]!);
  }
  q.set('offset', String(params.offset));
  q.set('limit', String(params.limit));
  return q.toString();
}

export const useFarmerList = (params: ListParams) =>
  useQuery({ queryKey: ['farmers', params], queryFn: () => api.get<Page<FarmerRow>>(`${BASE}?${query(params)}`), placeholderData: keepPreviousData });

export const useOptions = () =>
  useQuery({ queryKey: ['farmers', 'options'], queryFn: () => api.get<{ districts: string[]; genders: string[] }>(`${BASE}/options`), staleTime: 10 * 60 * 1000 });

export const useSummary = () =>
  useQuery({ queryKey: ['farmers', 'summary'], queryFn: () => api.get<Summary>(`${BASE}/summary`) });

export const useFarmer = (id: number | undefined) =>
  useQuery({ queryKey: ['farmers', id], queryFn: () => api.get<FarmerRecord>(`${BASE}/${id}`), enabled: id !== undefined });

const tab = <T,>(id: number, name: string) =>
  ({ queryKey: ['farmers', id, name], queryFn: () => api.get<T>(`${BASE}/${id}/${name}`) });

export const usePurchases = (id: number) => useQuery(tab<Purchase[]>(id, 'purchases'));
export const useSales = (id: number) => useQuery(tab<Sale[]>(id, 'sales'));
export const useSchemes = (id: number) => useQuery(tab<SchemeMembership[]>(id, 'schemes'));
export const useCards = (id: number) => useQuery(tab<Card[]>(id, 'cards'));
export const useAssets = (id: number) => useQuery(tab<Asset[]>(id, 'assets'));

export interface AccountLine { id: number; date?: string; type: string; amount?: number; balance?: number; reversed: boolean }
export interface Account { status: 'OK' | 'NOT_REGISTERED' | 'UNAVAILABLE'; message?: string; accountNumber?: string; balance?: number; lines: AccountLine[] }
export interface YearActivity { year: number; purchases: number; inputsBought: number; sales: number; produceSold: number }

export const useAccount = (id: number) => useQuery(tab<Account>(id, 'account'));
export const useActivity = (id: number) => useQuery(tab<YearActivity[]>(id, 'activity'));
