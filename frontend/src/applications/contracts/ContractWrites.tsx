import { Alert, Button, Group, Paper, SimpleGrid, Text } from '@mantine/core';
import { useMutation, useQuery, useQueryClient } from '@tanstack/react-query';
import { createColumnHelper } from '@tanstack/react-table';
import { useMemo } from 'react';
import { useNavigate } from 'react-router-dom';
import { api } from '@/api/client';
import { BarList, ChartPanel } from '@/components/Charts';
import { DataTable } from '@/components/DataTable';
import { FormDialog, type Field } from '@/components/FormDialog';
import { Figure } from '@/components/Record';
import { formatDate, formatMoney, formatMoneyShort, humanize } from '@/lib/format';
import { useProducts, type ContractRecord, type Product } from './api';
import { useBase } from './shared';

/** Contract writes (register, terms, products) and the contract dashboard. */

type Choice = { value: string; label: string };
type Choices = { contractTypes: Choice[]; transactionTypes: Choice[]; uoms: Choice[]; financialProducts: Choice[] };

const useContractChoices = () =>
  useQuery({ queryKey: ['contracts', 'choices'], queryFn: () => api.get<Choices>('/contracts/choices'), staleTime: 30 * 60 * 1000 });

const PRODUCT_TYPES: Choice[] = [
  { value: 'INPUT', label: 'Inputs' }, { value: 'COMMODITY', label: 'Commodities' },
  { value: 'SERVICE', label: 'Service' }, { value: 'FINANCIAL_PRODUCT', label: 'Financial product' },
];
const STATUSES: Choice[] = [
  { value: 'REGISTERED', label: 'Registered' }, { value: 'ACTIVE', label: 'Active' }, { value: 'COMPLETE', label: 'Complete' }, { value: 'EXPIRED', label: 'Expired' },
];
const COMMISSION: Choice[] = [{ value: 'FIXED', label: 'Fixed amount' }, { value: 'PERCENTAGE', label: 'Percentage' }];

export function RegisterContractButton() {
  const ch = useContractChoices();
  const navigate = useNavigate();
  const base = useBase();
  const fields: Field[] = [
    { name: 'contractorId', label: 'Contractor', kind: 'select', options: 'organizations', required: true, description: 'The organisation providing the goods or service' },
    { name: 'clientId', label: 'Client', kind: 'select', options: 'organizations', required: true },
    { name: 'contractType', label: 'Contract type', kind: 'select', options: ch.data?.contractTypes ?? [], required: true },
    { name: 'productType', label: 'What the contract covers', kind: 'select', options: PRODUCT_TYPES, required: true },
    { name: 'description', label: 'Description', kind: 'textarea', required: true },
    { name: 'volume', label: 'Agreed volume', kind: 'number', required: true },
    { name: 'uom', label: 'Unit', kind: 'select', options: ch.data?.uoms ?? [], required: true },
    { name: 'unitPrice', label: 'Unit price', kind: 'money', required: true },
    { name: 'transactionType', label: 'Transaction type', kind: 'select', options: ch.data?.transactionTypes ?? [], required: true },
    { name: 'effectiveDate', label: 'Effective from', kind: 'date', required: true },
    { name: 'duration', label: 'Duration (months)', kind: 'number', required: true },
    { name: 'syndicated', label: 'Syndicated', kind: 'switch' },
  ];
  return (
    <FormDialog mode="create" title="Register a contract" path="/contracts" fields={fields} submitLabel="Register" initial={{ duration: 12 }}
                onSaved={(r) => navigate(`${base}/${(r as { id: number }).id}`)}
                trigger={(open) => <Button size="compact-sm" color="navy.8" onClick={open}>Register contract</Button>} />
  );
}

export function EditContractButton({ id, d }: { id: number; d: ContractRecord }) {
  const ch = useContractChoices();
  const c = d.contract;
  const fields: Field[] = [
    { name: 'contractDescription', label: 'Description', kind: 'textarea', required: true },
    { name: 'contractType', label: 'Contract type', kind: 'select', options: ch.data?.contractTypes ?? [], required: true },
    { name: 'transactionType', label: 'Transaction type', kind: 'select', options: ch.data?.transactionTypes ?? [] },
    { name: 'contractVolume', label: 'Agreed volume', kind: 'number', required: true },
    { name: 'uom', label: 'Unit', kind: 'select', options: ch.data?.uoms ?? [] },
    { name: 'unitPrice', label: 'Unit price', kind: 'money' },
    { name: 'effectiveDate', label: 'Effective from', kind: 'date', required: true },
    { name: 'duration', label: 'Duration (months)', kind: 'number', required: true },
    { name: 'contractStatus', label: 'Status', kind: 'select', options: STATUSES, required: true },
    { name: 'syndicated', label: 'Syndicated', kind: 'switch' },
    { name: 'active', label: 'Active', kind: 'switch' },
  ];
  return (
    <FormDialog mode="edit" title={`Edit ${c.number}`} path={`/contracts/${id}`} fields={fields}
                initial={{ contractDescription: c.description ?? '', contractType: c.type ?? '', transactionType: d.transactionType && d.transactionType !== 'UNKNOWN' ? d.transactionType : '',
                           contractVolume: c.volume, uom: c.uom && c.uom !== 'UNKNOWN' ? c.uom : '', unitPrice: c.unitPrice, effectiveDate: c.effective?.slice(0, 10) ?? '',
                           duration: c.duration, contractStatus: c.status ?? '', syndicated: c.syndicated, active: c.active }} />
  );
}

const productCol = createColumnHelper<Product>();

export function ProductsTab({ id }: { id: number }) {
  const q = useProducts(id);
  const ch = useContractChoices();
  const qc = useQueryClient();
  const toggle = useMutation({
    mutationFn: (p: Product) => api.put(`/contracts/${id}/products/${p.kind}/${p.id}`, { active: !p.active }),
    onSuccess: () => qc.invalidateQueries(),
  });
  const priceFields: Field[] = [
    { name: 'contractPrice', label: 'Contract price', kind: 'money' },
    { name: 'commissionValue', label: 'Commission', kind: 'number' },
    { name: 'commissionType', label: 'Commission type', kind: 'select', options: COMMISSION },
  ];
  const columns = useMemo(() => [
    productCol.accessor((p) => p.name ?? `${humanize(p.kind)} ${p.productId}`, { id: 'name', header: 'Product', meta: { width: '30%' }, cell: (c) => <b>{c.getValue()}</b> }),
    productCol.accessor((p) => humanize(p.kind), { id: 'kind', header: 'Kind', meta: { width: '13%' } }),
    productCol.accessor('price', { header: 'Contract price (K)', meta: { width: '15%', align: 'right', mono: true }, cell: (c) => (c.row.original.kind === 'FINANCIAL_PRODUCT' ? '–' : formatMoney(c.getValue(), false)) }),
    productCol.accessor((p) => (Number(p.commission) ? `${Number(p.commission).toLocaleString('en-GB')}${p.commissionType === 'PERCENTAGE' ? '%' : ''}` : '–'),
      { id: 'commission', header: 'Commission', meta: { width: '12%', align: 'right' } }),
    productCol.accessor('added', { header: 'Added', meta: { width: '10%', nowrap: true }, cell: (c) => formatDate(c.getValue()) }),
    productCol.display({ id: 'act', header: '', meta: { width: '20%', align: 'right' }, cell: (c) => {
      const p = c.row.original;
      if (p.kind === 'FINANCIAL_PRODUCT') {
        return <Button size="compact-xs" variant="subtle" color={p.active ? 'red' : 'green'} loading={toggle.isPending} onClick={() => toggle.mutate(p)}>{p.active ? 'Off' : 'On'}</Button>;
      }
      return (
        <Group gap={4} justify="flex-end" wrap="nowrap">
          <FormDialog mode="edit" title={`${p.name ?? 'Product'} on this contract`} path={`/contracts/${id}/products/${p.kind}/${p.id}`} fields={priceFields}
                      initial={{ contractPrice: p.price, commissionValue: p.commission, commissionType: p.commissionType && p.commissionType !== 'UNKNOWN' ? p.commissionType : '' }}
                      trigger={(open) => <Button size="compact-xs" variant="light" color="navy.8" onClick={open}>Edit</Button>} />
          <Button size="compact-xs" variant="subtle" color={p.active ? 'red' : 'green'} loading={toggle.isPending} onClick={() => toggle.mutate(p)}>{p.active ? 'Off' : 'On'}</Button>
        </Group>
      );
    } }),
  ], [id, toggle]); // eslint-disable-line react-hooks/exhaustive-deps
  const add = (kind: 'INPUT' | 'COMMODITY' | 'FINANCIAL_PRODUCT', label: string, options: Field['options']) => (
    <FormDialog mode="create" title={`Add ${label.toLowerCase()} to the contract`} path={`/contracts/${id}/products`} submitLabel="Add" initial={{ kind }}
                fields={kind === 'FINANCIAL_PRODUCT'
                  ? [{ name: 'productId', label, kind: 'select', options, required: true }]
                  : [{ name: 'productId', label, kind: 'select', options, required: true },
                     { name: 'price', label: 'Contract price', kind: 'money', required: true },
                     { name: 'commissionValue', label: 'Commission', kind: 'number' },
                     { name: 'commissionType', label: 'Commission type', kind: 'select', options: COMMISSION }]}
                trigger={(open) => <Button size="compact-xs" variant="light" color="navy.8" onClick={open}>Add {label.toLowerCase()}</Button>} />
  );
  return (
    <>
      {toggle.isError && <Alert color="red" variant="light" mb="xs">{(toggle.error as Error).message}</Alert>}
      <DataTable label="Contract products" data={q.data ?? []} columns={columns} getRowId={(p) => `${p.kind}-${p.id}`}
                 isActive={(p) => p.active} loading={q.isLoading}
                 footer={q.isError ? `Could not load: ${(q.error as Error).message}` : `${q.data?.length ?? 0} products`}
                 footerRight={<Group gap={4}>{add('INPUT', 'Input', 'inputs')}{add('COMMODITY', 'Commodity', 'commodities')}{add('FINANCIAL_PRODUCT', 'Financial product', ch.data?.financialProducts ?? [])}</Group>}
                 emptyMessage="No products are priced on this contract." />
    </>
  );
}

interface Dashboard {
  volume: number; uom?: string; delivered: number; value: number; transactions: number; farmers: number;
  effective?: string; ends?: string; byMonth: { period: string; transactions: number; quantity: number; value: number }[];
  products: { label: string; transactions: number; quantity: number; value: number }[];
  locations: { label: string; transactions: number; quantity: number; value: number }[];
}

export function ContractDashboard({ id }: { id: number }) {
  const q = useQuery({ queryKey: ['contracts', id, 'dashboard'], queryFn: () => api.get<Dashboard>(`/contracts/${id}/dashboard`) });
  const d = q.data;
  if (q.isError) return <Text c="dimmed">Could not load: {(q.error as Error).message}</Text>;
  const unit = d?.uom && d.uom !== 'UNKNOWN' ? ` ${humanize(d.uom)}` : '';
  const months = d?.byMonth ?? [];
  return (
    <>
      <Paper withBorder p="sm" mb="md">
        <Group gap="xl">
          <Figure label="Agreed volume" value={d ? `${Number(d.volume).toLocaleString('en-GB')}${unit}` : '…'} />
          <Figure label="Delivered" value={d ? `${Number(d.delivered).toLocaleString('en-GB')}${unit}${Number(d.volume) ? ` (${Math.round((Number(d.delivered) / Number(d.volume)) * 100)}%)` : ''}` : '…'} />
          <Figure label="Value" value={d ? formatMoneyShort(d.value) : '…'} mono />
          <Figure label="Transactions" value={d ? d.transactions.toLocaleString('en-GB') : '…'} />
          <Figure label="Beneficiaries" value={d ? d.farmers.toLocaleString('en-GB') : '…'} />
          <Figure label="Runs" value={d ? `${formatDate(d.effective)} – ${formatDate(d.ends)}` : '…'} />
        </Group>
      </Paper>
      <SimpleGrid cols={{ base: 1, md: 2 }}>
        <ChartPanel title="Last twelve active months (K)">
          <BarList bars={months.slice(-12).reverse().map((m) => ({ label: `${m.period} · ${m.transactions.toLocaleString('en-GB')}`, count: Number(m.value) }))}
                   max={12} format={(v) => formatMoneyShort(v)} empty={q.isLoading ? 'Loading…' : 'No transactions.'} />
        </ChartPanel>
        <ChartPanel title="By product (K)">
          <BarList bars={(d?.products ?? []).map((p) => ({ label: `${p.label} · ${p.transactions.toLocaleString('en-GB')}`, count: Number(p.value) }))}
                   format={(v) => formatMoneyShort(v)} empty={q.isLoading ? 'Loading…' : 'No transactions.'} />
        </ChartPanel>
        <ChartPanel title="By location (K)">
          <BarList bars={(d?.locations ?? []).map((p) => ({ label: `${p.label} · ${p.transactions.toLocaleString('en-GB')}`, count: Number(p.value) }))}
                   format={(v) => formatMoneyShort(v)} empty={q.isLoading ? 'Loading…' : 'No transactions.'} />
        </ChartPanel>
      </SimpleGrid>
    </>
  );
}
