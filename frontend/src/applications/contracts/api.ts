import { keepPreviousData, useQuery } from '@tanstack/react-query';
import { api } from '@/api/client';

/** Contract types (services types) as words. */
export const TYPE_LABELS: Record<string, string> = {
  INPUT_DISTRIBUTION: 'Input distribution',
  INPUT_SUPPLY: 'Input supply',
  COMMODITY_PURCHASING: 'Commodity purchasing',
  COMMODITY_SUPPLY: 'Commodity supply',
  COMMODITY_PRODUCTION: 'Commodity production',
  AGENCY: 'Agency',
  FINANCIAL: 'Financial',
  BANKING: 'Banking',
  ADVISORY: 'Advisory',
  BROKERING: 'Brokering',
  TECHNICAL_SUPPORT: 'Technical support',
  BUSINESS_SUPPORT: 'Business support',
  MECHANIZATION_SUPPORT: 'Mechanisation',
  TILLING_SERVICE: 'Tilling',
  LOGISTICS_SUPPORT: 'Logistics',
  SCHEME_MANAGEMENT: 'Scheme management',
  OUT_GROWER: 'Out-grower',
  UNKNOWN: 'Unknown',
};
export const typeLabel = (t?: string) => (t ? TYPE_LABELS[t] ?? t : '–');

export interface ContractRow {
  id: number;
  number: string;
  description?: string;
  type?: string;
  productType?: string;
  service?: string;
  clientId: number;
  client?: string;
  contractorId: number;
  contractor?: string;
  effective?: string;
  duration?: number;
  volume: number;
  uom?: string;
  unitPrice: number;
  syndicated: boolean;
  status?: string;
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
  status?: string;
  view: string;
  offset: number;
  limit: number;
}

export interface Summary {
  contracts: number;
  current: number;
  active: number;
  completed: number;
  syndicated: number;
  currentValue: number;
  byType: { key: string; count: number }[];
  byStatus: { key: string; count: number }[];
  byClient: { key: string; count: number }[];
  recent: ContractRow[];
}

export interface ContractRecord {
  contract: ContractRow;
  transactionType?: string;
  created?: string;
  figures: { inputs: number; commodities: number; transactions: number; quantity: number; value: number; lastTransaction?: string };
}

export interface Product {
  id: number;
  kind: 'INPUT' | 'COMMODITY' | 'FINANCIAL_PRODUCT';
  productId: number;
  name?: string;
  price: number;
  commission: number;
  commissionType?: string;
  active: boolean;
  added?: string;
}

export interface Transaction {
  id: number;
  date?: string;
  product?: string;
  quantity: number;
  value: number;
  farmerId?: number;
  farmer?: string;
  location?: string;
  status?: string;
}

const BASE = '/contracts';

function query(params: Record<string, string | number | undefined>) {
  const q = new URLSearchParams();
  for (const [k, v] of Object.entries(params)) if (v !== undefined && v !== '') q.set(k, String(v));
  return q.toString();
}

export const useContractList = (params: ListParams) =>
  useQuery({ queryKey: ['contracts', params], queryFn: () => api.get<Page<ContractRow>>(`${BASE}?${query({ ...params })}`), placeholderData: keepPreviousData });
export const useOptions = () =>
  useQuery({ queryKey: ['contracts', 'options'], queryFn: () => api.get<{ types: string[]; statuses: string[] }>(`${BASE}/options`), staleTime: 10 * 60 * 1000 });
export const useSummary = () =>
  useQuery({ queryKey: ['contracts', 'summary'], queryFn: () => api.get<Summary>(`${BASE}/summary`) });
export const useContract = (id: number | undefined) =>
  useQuery({ queryKey: ['contracts', id], queryFn: () => api.get<ContractRecord>(`${BASE}/${id}`), enabled: id !== undefined });
export const useProducts = (id: number) =>
  useQuery({ queryKey: ['contracts', id, 'products'], queryFn: () => api.get<Product[]>(`${BASE}/${id}/products`) });
export const useTransactions = (id: number) =>
  useQuery({ queryKey: ['contracts', id, 'transactions'], queryFn: () => api.get<Transaction[]>(`${BASE}/${id}/transactions`) });
