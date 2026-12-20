import { Anchor } from '@mantine/core';
import { Link, useParams } from 'react-router-dom';
import { StatusChip } from '@/components/StatusChip';
import { ViewSwitch } from '@/components/Page';
import { formatMoney } from '@/lib/format';

export function useBase() {
  const { module, app } = useParams();
  return `/${module}/${app}`;
}

export function AppViews() {
  const base = useBase();
  return <ViewSwitch label="Commodities views" views={[{ label: 'Dashboard', to: base }, { label: 'List', to: `${base}/list` }]} />;
}

export function ActiveChip({ active }: { active: boolean }) {
  return active ? <StatusChip label="Active" tone="good" /> : <StatusChip label="Inactive" tone="neutral" />;
}

export function CommodityLink({ id, name }: { id: number; name: string }) {
  const base = useBase();
  return <Anchor component={Link} to={`${base}/${id}`} fw={600} c="dark.8" underline="hover">{name}</Anchor>;
}

/** Catalogue price, or the range when traders list it at different prices. */
export function priceRange(min?: number, max?: number) {
  if (min === undefined || min === null) return '–';
  if (max === undefined || max === null || max === min) return formatMoney(min);
  return `${formatMoney(min)} – ${formatMoney(max)}`;
}

/** A quantity with its unit; no unit when purchases were recorded in more than one. */
export function quantity(value: number | undefined, uom?: string) {
  if (value === undefined || value === null) return '–';
  const n = Number(value).toLocaleString('en-GB', { maximumFractionDigits: 2 });
  return uom ? `${n} ${unitLabel(uom)}` : n;
}

const UNITS: Record<string, string> = { WEIGHT_KG: 'kg', KG: 'kg', KGS: 'kg', LITRES: 'litres', LITERS: 'litres', LITRE: 'litres', TONNES: 'tonnes', BAGS: 'bags', UNITS: 'units' };

/** A stored unit code as people write it: "WEIGHT_KG" → "kg". */
export function unitLabel(uom: string) {
  return UNITS[uom.toUpperCase()] ?? uom.toLowerCase().replace(/_/g, ' ');
}

export const PURCHASE_STATUS: Record<string, string> = {
  DELIVERED: 'Pending valuation',
  INVOICE_PROCESSING_COMMENCED: 'Invoice processing',
  SCHEDULED_FOR_COLLECTION: 'Collection scheduled',
};
