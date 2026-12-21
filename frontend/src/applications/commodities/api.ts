import { keepPreviousData, useQuery } from '@tanstack/react-query';
import { api } from '@/api/client';

export interface CommodityRow {
  id: number;
  name: string;
  description?: string;
  traders: number;
  minPrice?: number;
  maxPrice?: number;
  stock: number;
  purchases: number;
  quantityBought: number;
  /** Unit of the purchases; empty when they were recorded in more than one unit. */
  uom?: string;
  valueBought: number;
  lastPurchase?: string;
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
  status?: string;
  trading?: string;
  sort?: string;
  offset: number;
  limit: number;
}

export interface Amount {
  label: string;
  value: number;
  key?: string;
}

export interface Summary {
  commodities: number;
  active: number;
  traders: number;
  listings: number;
  purchases: number;
  valueBought: number;
  valueThisYear: number;
  farmersSelling: number;
  byCommodity: Amount[];
  byBuyer: Amount[];
  boughtByMonth: { month: string; value: number }[];
  mostBought: CommodityRow[];
}

export interface CommodityRecord {
  code: string | null;
  id: number;
  name: string;
  description?: string;
  minPrice?: number;
  maxPrice?: number;
  batchedInspection: boolean;
  active: boolean;
  created?: string;
  figures: {
    traders: number;
    stock: number;
    schemes: number;
    contracts: number;
    purchases: number;
    quantityBought: number;
    uom?: string;
    valueBought: number;
    farmers: number;
    lastPurchase?: string;
  };
}

export interface Trader {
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

export interface Purchase {
  id: number;
  number?: string;
  time?: string;
  buyerId?: number;
  buyer?: string;
  locationId?: number;
  location?: string;
  farmerId?: number;
  farmer?: string;
  quantity: number;
  uom?: string;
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
  price?: number;
  active: boolean;
  added?: string;
}

const BASE = '/commodities';

function query(params: Record<string, string | number | undefined>) {
  const q = new URLSearchParams();
  for (const [k, v] of Object.entries(params)) if (v !== undefined && v !== '') q.set(k, String(v));
  return q.toString();
}

export const useCommodityList = (params: ListParams) =>
  useQuery({ queryKey: ['commodities', params], queryFn: () => api.get<Page<CommodityRow>>(`${BASE}?${query({ ...params })}`), placeholderData: keepPreviousData });

export const useSummary = () =>
  useQuery({ queryKey: ['commodities', 'summary'], queryFn: () => api.get<Summary>(`${BASE}/summary`) });

export const useCommodity = (id: number | undefined) =>
  useQuery({ queryKey: ['commodities', id], queryFn: () => api.get<CommodityRecord>(`${BASE}/${id}`), enabled: id !== undefined });

export const useTraders = (id: number) =>
  useQuery({ queryKey: ['commodities', id, 'traders'], queryFn: () => api.get<Trader[]>(`${BASE}/${id}/traders`) });

export const useStock = (id: number) =>
  useQuery({ queryKey: ['commodities', id, 'stock'], queryFn: () => api.get<StockRow[]>(`${BASE}/${id}/stock`) });

export const usePurchases = (id: number, search: string, offset: number) =>
  useQuery({
    queryKey: ['commodities', id, 'purchases', search, offset],
    queryFn: () => api.get<Page<Purchase>>(`${BASE}/${id}/purchases?${query({ search, offset, limit: 100 })}`),
    placeholderData: keepPreviousData,
  });

export const useContracts = (id: number) =>
  useQuery({ queryKey: ['commodities', id, 'contracts'], queryFn: () => api.get<ContractLink[]>(`${BASE}/${id}/contracts`) });

export const useSchemes = (id: number) =>
  useQuery({ queryKey: ['commodities', id, 'schemes'], queryFn: () => api.get<SchemeLink[]>(`${BASE}/${id}/schemes`) });
