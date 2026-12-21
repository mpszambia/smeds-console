import { keepPreviousData, useQuery } from '@tanstack/react-query';
import { api } from '@/api/client';

export interface RetailerRow {
  id: number;
  name: string;
  code?: string;
  outlet?: string;
  town?: string;
  district?: string;
  contact?: string;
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
  district?: string;
  status?: string;
  offset: number;
  limit: number;
}

export interface Summary {
  registered: number;
  active: number;
  inactive: number;
  onboardedThisYear: number;
  salesLast30Days: number;
  byDistrict: { label: string; count: number }[];
  salesByMonth: { month: string; value: number }[];
  recentlyOnboarded: RetailerRow[];
}

export interface Outlet {
  id: number;
  name: string;
  type?: string;
  town?: string;
  district?: string;
  street?: string;
  active: boolean;
}

export interface RetailerRecord {
  id: number;
  name: string;
  code?: string;
  shortName?: string;
  description?: string;
  contact?: string;
  contactPhone?: string;
  contactEmail?: string;
  companyRegistration?: string;
  active: boolean;
  onboarded?: string;
  outlets: Outlet[];
  figures: { sales: number; salesValue: number; farmersServed: number; productsSold: number; lastSale?: string };
}

export interface Farmer {
  id: number;
  name: string;
  nrc?: string;
  gender?: string;
  town?: string;
  purchases: number;
  value: number;
  lastPurchase?: string;
}

export interface Product {
  productId: number;
  productType?: string;
  name: string;
  quantity: number;
  value: number;
  lastSold?: string;
}

const BASE = '/sme-retailers';

function query(params: ListParams) {
  const q = new URLSearchParams();
  if (params.search) q.set('search', params.search);
  if (params.district) q.set('district', params.district);
  if (params.status) q.set('status', params.status);
  q.set('offset', String(params.offset));
  q.set('limit', String(params.limit));
  return q.toString();
}

export const useRetailers = (params: ListParams) =>
  useQuery({ queryKey: ['sme-retailers', params], queryFn: () => api.get<Page<RetailerRow>>(`${BASE}?${query(params)}`), placeholderData: keepPreviousData });

export const useDistricts = () =>
  useQuery({ queryKey: ['sme-retailers', 'districts'], queryFn: () => api.get<string[]>(`${BASE}/districts`), staleTime: 10 * 60 * 1000 });

export const useSummary = () =>
  useQuery({ queryKey: ['sme-retailers', 'summary'], queryFn: () => api.get<Summary>(`${BASE}/summary`) });

export const useRetailer = (id: number | undefined) =>
  useQuery({ queryKey: ['sme-retailers', id], queryFn: () => api.get<RetailerRecord>(`${BASE}/${id}`), enabled: id !== undefined });

export const useFarmers = (id: number) =>
  useQuery({ queryKey: ['sme-retailers', id, 'farmers'], queryFn: () => api.get<Farmer[]>(`${BASE}/${id}/farmers`) });

export const useProducts = (id: number) =>
  useQuery({ queryKey: ['sme-retailers', id, 'products'], queryFn: () => api.get<Product[]>(`${BASE}/${id}/products`) });

export interface Purchase {
  id: number; number?: string; time?: string; purchaseType?: string; farmerId?: number; farmer?: string; nrc?: string;
  location?: string; commodity?: string; quantity?: number; uom?: string; value?: number; status?: string;
}

/** Produce bought from farmers at this retailer's outlets (latest 1,000). */
export const usePurchases = (id: number) =>
  useQuery({ queryKey: ['sme-retailers', id, 'purchases'], queryFn: () => api.get<Purchase[]>(`${BASE}/${id}/purchases`) });
