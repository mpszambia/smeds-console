import { keepPreviousData, useQuery } from '@tanstack/react-query';
import { api } from '@/api/client';

export type Kind = 'credit' | 'input-purchase' | 'input-allocation' | 'commodity-purchase' | 'out-grower' | 'contributions';

export const KIND_LABELS: Record<Kind, string> = {
  'input-purchase': 'Input purchase',
  'input-allocation': 'Input allocation',
  'commodity-purchase': 'Commodity purchase',
  credit: 'Credit',
  'out-grower': 'Out-grower',
  contributions: 'Beneficiary contributions',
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

export interface Paged<T> { total: number; offset: number; limit: number; rows: T[] }
export interface Allocation {
  id: number; farmerId: number; farmer: string; nrc?: string; district?: string; input?: string;
  allocated: number; collected?: number | null; lastCollected?: string | null; collectedAt?: string | null;
}
export interface Deposit { reference: string; location?: string; collected?: string; contributions: number; amount: number; statuses: Record<string, number> }
export interface Contribution {
  id: number; farmerId: number; farmer?: string; nrc?: string; amount: number; status: string; location?: string;
  terminal?: string; collected?: string; recordedBy?: string;
}
export interface CardHolder { cardId: number; farmerId: number; farmer?: string; nrc?: string; cardNumber?: string; storage?: string; town?: string; issued?: string }
export interface CreditRun { id: number; amount: number; reference?: string; status?: string; credited: boolean; creditedOn?: string; created?: string; cards: number; issued: number }
export interface CardCredit {
  id: number; runId?: number | null; farmerId: number; farmer?: string; nrc?: string; amount: number; type?: string;
  disbursed: boolean; disbursedOn?: string; disbursedAt?: string; active: boolean; created?: string;
}
export interface CreditView { runs: CreditRun[]; credits: CardCredit[]; total: number; value: number }
export interface CountItem { label: string; count: number; value?: number | null }
export interface SchemeDashboard {
  farmers: number; withCards: number; verifiedFarmers: number; farmersByDistrict: CountItem[]; enrolmentsByYear: CountItem[];
  contributionsByStatus: CountItem[]; allocations: number; allocated: number; collected: number;
  cardCredits: number; cardCreditValue: number; cardCreditSpent: number; purchasesByYear: CountItem[]; salesByYear: CountItem[];
}

const qs = (o: Record<string, string | number | undefined>) =>
  Object.entries(o).filter(([, v]) => v !== undefined && v !== '').map(([k, v]) => `${k}=${encodeURIComponent(String(v))}`).join('&');

export const useAllocations = (id: number, search: string, offset: number) =>
  useQuery({ queryKey: ['schemes', id, 'allocations', search, offset], placeholderData: keepPreviousData,
             queryFn: () => api.get<Paged<Allocation>>(`/schemes/${id}/allocations?${qs({ search, offset })}`) });
export const useDeposits = (id: number) =>
  useQuery({ queryKey: ['schemes', id, 'deposits'], queryFn: () => api.get<Deposit[]>(`/schemes/${id}/deposits`) });
export const useContributions = (id: number, reference?: string) =>
  useQuery({ queryKey: ['schemes', id, 'deposits', reference], enabled: reference !== undefined,
             queryFn: () => api.get<Contribution[]>(`/schemes/${id}/deposits/${encodeURIComponent(reference ?? '')}/contributions`) });
export const useCardHolders = (id: number, search: string, offset: number) =>
  useQuery({ queryKey: ['schemes', id, 'cards', search, offset], placeholderData: keepPreviousData,
             queryFn: () => api.get<Paged<CardHolder>>(`/schemes/${id}/cards?${qs({ search, offset })}`) });
export const useCredit = (id: number, run?: number) =>
  useQuery({ queryKey: ['schemes', id, 'credit', run], placeholderData: keepPreviousData,
             queryFn: () => api.get<CreditView>(`/schemes/${id}/credit?${qs({ run })}`) });
export interface SchemeAmount { key?: string | null; label?: string | null; count: number; value: number; quantity?: number | null; uom?: string | null }
export interface SchemeCommerce {
  sales: number; sold: number; beneficiaries: number; averageSale: number; soldThisMonth: number; lastSale?: string;
  purchases: number; bought: number; suppliers: number; lastPurchase?: string;
  creditsIssued: number; creditIssued: number; creditsCollected: number; creditCollected: number;
  salesByMonth: SchemeAmount[]; topProducts: SchemeAmount[]; salesByLocation: SchemeAmount[]; salesByKind: SchemeAmount[];
  purchasesByMonth: SchemeAmount[]; purchasesByCommodity: SchemeAmount[]; purchasesByLocation: SchemeAmount[]; creditByMonth: SchemeAmount[];
}
export const useSchemeCommerce = (id: number) =>
  useQuery({ queryKey: ['schemes', id, 'commerce'], queryFn: () => api.get<SchemeCommerce>(`/schemes/${id}/commerce`) });

export const useSchemeDashboard = (id: number) =>
  useQuery({ queryKey: ['schemes', id, 'dashboard'], queryFn: () => api.get<SchemeDashboard>(`/schemes/${id}/dashboard`) });
