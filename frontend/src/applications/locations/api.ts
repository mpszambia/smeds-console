import { keepPreviousData, useMutation, useQuery, useQueryClient } from '@tanstack/react-query';
import { api } from '@/api/client';

export const TYPE_LABELS: Record<string, string> = {
  HEAD_OFFICE: 'Head office',
  REGIONAL_OFFICE: 'Regional office',
  BRANCH: 'Branch',
  BANK_BRANCH: 'Bank branch',
  COOPERATIVE_STORE: 'Co-operative store',
  RETAIL_OUTLET: 'Retail outlet',
  HOLDING_DEPOT: 'Holding depot',
  SATELLITE_DEPOT: 'Satellite depot',
  UNKNOWN: 'Unknown',
};
export const typeLabel = (t?: string) => (t ? TYPE_LABELS[t] ?? t : '–');

export interface LocationRow {
  id: number;
  name: string;
  code?: string;
  type?: string;
  organizationId?: number;
  organization?: string;
  town?: string;
  district?: string;
  mapped: boolean;
  active: boolean;
  created?: string;
}

export interface Page<T> { total: number; offset: number; limit: number; rows: T[] }

export interface ListParams {
  search?: string;
  type?: string;
  district?: string;
  organization?: string;
  status?: string;
  offset: number;
  limit: number;
}

export interface Summary {
  locations: number;
  active: number;
  mapped: number;
  approximate: number;
  withSales: number;
  byType: { key: string; count: number }[];
  byDistrict: { key: string; count: number }[];
  byProvince: { key: string; count: number }[];
  busiest: { id: number; name: string; organization?: string; sales: number; value: number }[];
  recent: LocationRow[];
}

export interface LocationRecord {
  id: number;
  name: string;
  code?: string;
  type?: string;
  organizationId?: number;
  organization?: string;
  organizationType?: string;
  phone?: string;
  street?: string;
  town?: string;
  district?: string;
  province?: string;
  latitude?: number;
  longitude?: number;
  /** False when the coordinates are the registration form's default point, not a recorded position. */
  surveyed: boolean;
  /** Where to show the location while its position isn't recorded: near its district's centre. */
  approxLatitude?: number;
  approxLongitude?: number;
  capacity: number;
  minLevel: number;
  maxLevel: number;
  active: boolean;
  created?: string;
  figures: {
    users: number; products: number; schemes: number; farmersRegistered: number;
    sales: number; salesValue: number; lastSale?: string; purchases: number; purchasesValue: number; lastPurchase?: string;
  };
}

export interface Product { inputId: number; name?: string; inputType?: string; owner?: string; price: number; active: boolean }
export interface Sale { id: number; date?: string; farmerId?: number; farmer?: string; items: number; total: number; status?: string }
export interface Purchase { id: number; date?: string; commodity?: string; quantity: number; uom?: string; value: number; farmerId?: number; farmer?: string; status?: string }
export interface Person { id: number; name: string; userName?: string; role?: string; enabled: boolean; created?: string }
export interface Farmer { id: number; name: string; nrc?: string; gender?: string; registered?: string; active: boolean }

const BASE = '/locations';

function query(params: Record<string, string | number | undefined>) {
  const q = new URLSearchParams();
  for (const [k, v] of Object.entries(params)) if (v !== undefined && v !== '') q.set(k, String(v));
  return q.toString();
}

export const useLocationList = (params: ListParams) =>
  useQuery({ queryKey: ['locations', params], queryFn: () => api.get<Page<LocationRow>>(`${BASE}?${query({ ...params })}`), placeholderData: keepPreviousData });
export const useOptions = () =>
  useQuery({ queryKey: ['locations', 'options'], queryFn: () => api.get<{ types: string[]; districts: string[] }>(`${BASE}/options`), staleTime: 10 * 60 * 1000 });
export const useSummary = () =>
  useQuery({ queryKey: ['locations', 'summary'], queryFn: () => api.get<Summary>(`${BASE}/summary`) });
export const useLocation = (id: number | undefined) =>
  useQuery({ queryKey: ['locations', id], queryFn: () => api.get<LocationRecord>(`${BASE}/${id}`), enabled: id !== undefined });
const tab = <T,>(id: number, name: string) => ({ queryKey: ['locations', id, name], queryFn: () => api.get<T>(`${BASE}/${id}/${name}`) });
export const useProducts = (id: number) => useQuery(tab<Product[]>(id, 'products'));
export const useSales = (id: number) => useQuery(tab<Sale[]>(id, 'sales'));
export const usePurchases = (id: number) => useQuery(tab<Purchase[]>(id, 'purchases'));
export const useUsers = (id: number) => useQuery(tab<Person[]>(id, 'users'));
export const useFarmers = (id: number, search: string, offset: number) =>
  useQuery({ queryKey: ['locations', id, 'farmers', search, offset], queryFn: () => api.get<Page<Farmer>>(`${BASE}/${id}/farmers?${query({ search, offset, limit: 100 })}`), placeholderData: keepPreviousData });

export interface Pin { id: number; name: string; type?: string; organization?: string; lat: number; lng: number; active: boolean; surveyed: boolean; approximate: boolean }
export const usePins = () =>
  useQuery({ queryKey: ['locations', 'map'], queryFn: () => api.get<Pin[]>(`${BASE}/map`), staleTime: 5 * 60 * 1000 });

/** Saves a location's position (from the map editor). Refreshes the record and the map on success. */
export function useSetPosition(id: number) {
  const qc = useQueryClient();
  return useMutation({
    mutationFn: (p: { latitude: number; longitude: number }) => api.put<LocationRecord>(`${BASE}/${id}/position`, p),
    onSuccess: (record) => {
      qc.setQueryData(['locations', id], record);
      qc.invalidateQueries({ queryKey: ['locations', 'map'] });
      qc.invalidateQueries({ queryKey: ['locations', 'summary'] });
    },
  });
}
