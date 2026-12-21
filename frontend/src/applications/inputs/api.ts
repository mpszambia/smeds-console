import { keepPreviousData, useQuery } from '@tanstack/react-query';
import { api } from '@/api/client';

export interface InputRow {
  id: number;
  name: string;
  description?: string;
  typeId?: number;
  type?: string;
  supplierId?: number;
  supplier?: string;
  unitPrice?: number;
  uom?: string;
  distributors: number;
  minPrice?: number;
  maxPrice?: number;
  stock: number;
  sales: number;
  quantitySold: number;
  valueSold: number;
  lastSale?: string;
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
  type?: string;
  supplier?: string;
  status?: string;
  trading?: string;
  sort?: string;
  offset: number;
  limit: number;
}

export interface Option {
  id: number;
  name: string;
  inputs: number;
}

export interface Amount {
  label: string;
  value: number;
  key?: string;
}

export interface Summary {
  inputs: number;
  active: number;
  types: number;
  suppliers: number;
  distributors: number;
  listings: number;
  sales: number;
  valueSold: number;
  valueThisYear: number;
  farmersBuying: number;
  byInput: Amount[];
  byType: Amount[];
  bySupplier: Amount[];
  soldByMonth: { month: string; value: number }[];
  bestSelling: InputRow[];
}

export interface InputRecord {
  input: InputRow;
  vendorProductId?: string;
  figures: {
    distributors: number;
    stock: number;
    schemes: number;
    contracts: number;
    sales: number;
    quantitySold: number;
    valueSold: number;
    farmers: number;
    retailers: number;
    lastSale?: string;
  };
}

export interface Distributor {
  id: number;
  organizationId?: number;
  organization?: string;
  organizationType?: string;
  price?: number;
  stock: number;
  active: boolean;
  listed?: string;
}

export interface StockRow {
  locationId: number;
  location?: string;
  locationType?: string;
  organizationId?: number;
  organization?: string;
  town?: string;
  district?: string;
  quantity: number;
  updated?: string;
}

export interface Sale {
  id: number;
  transactionId: number;
  time?: string;
  farmerId?: number;
  farmer?: string;
  retailerId?: number;
  retailer?: string;
  locationId?: number;
  location?: string;
  quantity: number;
  price?: number;
  value: number;
  status?: string;
}

export interface ContractLink {
  id: number;
  contractId: number;
  number?: string;
  contractType?: string;
  clientId?: number;
  client?: string;
  contractorId?: number;
  contractor?: string;
  price?: number;
  status?: string;
  active: boolean;
}

export interface SchemeLink {
  id: number;
  schemeId: number;
  scheme?: string;
  owner?: string;
  allocation?: number;
  cost?: number;
  active: boolean;
  added?: string;
}

const BASE = '/inputs';

function query(params: Record<string, string | number | undefined>) {
  const q = new URLSearchParams();
  for (const [k, v] of Object.entries(params)) if (v !== undefined && v !== '') q.set(k, String(v));
  return q.toString();
}

export const useInputList = (params: ListParams) =>
  useQuery({ queryKey: ['inputs', params], queryFn: () => api.get<Page<InputRow>>(`${BASE}?${query({ ...params })}`), placeholderData: keepPreviousData });

export const useOptions = () =>
  useQuery({ queryKey: ['inputs', 'options'], queryFn: () => api.get<{ types: Option[]; suppliers: Option[] }>(`${BASE}/options`), staleTime: 10 * 60 * 1000 });

export const useSummary = () =>
  useQuery({ queryKey: ['inputs', 'summary'], queryFn: () => api.get<Summary>(`${BASE}/summary`) });

export const useInput = (id: number | undefined) =>
  useQuery({ queryKey: ['inputs', id], queryFn: () => api.get<InputRecord>(`${BASE}/${id}`), enabled: id !== undefined });

export const useDistributors = (id: number) =>
  useQuery({ queryKey: ['inputs', id, 'distributors'], queryFn: () => api.get<Distributor[]>(`${BASE}/${id}/distributors`) });

export const useStock = (id: number) =>
  useQuery({ queryKey: ['inputs', id, 'stock'], queryFn: () => api.get<StockRow[]>(`${BASE}/${id}/stock`) });

export const useSales = (id: number, search: string, offset: number) =>
  useQuery({
    queryKey: ['inputs', id, 'sales', search, offset],
    queryFn: () => api.get<Page<Sale>>(`${BASE}/${id}/sales?${query({ search, offset, limit: 100 })}`),
    placeholderData: keepPreviousData,
  });

export const useContracts = (id: number) =>
  useQuery({ queryKey: ['inputs', id, 'contracts'], queryFn: () => api.get<ContractLink[]>(`${BASE}/${id}/contracts`) });

export const useSchemes = (id: number) =>
  useQuery({ queryKey: ['inputs', id, 'schemes'], queryFn: () => api.get<SchemeLink[]>(`${BASE}/${id}/schemes`) });
