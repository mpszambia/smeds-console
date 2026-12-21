import { Anchor, Paper, Select, SegmentedControl, Stack, Text, TextInput, Button, Group } from '@mantine/core';
import { IconSearch, IconX } from '@tabler/icons-react';
import { createColumnHelper } from '@tanstack/react-table';
import { useMemo } from 'react';
import { Link, Route, Routes, useParams } from 'react-router-dom';
import { BarList, ChartPanel } from '@/components/Charts';
import { DataTable } from '@/components/DataTable';
import { ActionIcon } from '@mantine/core';
import { IconPencil } from '@tabler/icons-react';
import { FormDialog } from '@/components/FormDialog';
import { useNavigate } from 'react-router-dom';
import { FigureTile } from '@/components/FigureTile';
import { FilterBar, Page, PageHeader } from '@/components/Page';
import { DetailList, Figure, RecordHeader, RecordTabs } from '@/components/Record';
import { formatDate, formatMoney, formatMoneyShort, humanize } from '@/lib/format';
import {
  ActiveChip, AppLink, AppViews, fmtCount, fmtNumber, query, subText, useBase, useGet, useLinks, useListState, usePaged,
  type Count, type Page as Paged,
} from '../common';

/** Services. Addresses inside /app/<module>/services: (none) dashboard · list · <id> record and its views. */
export function ServicesApp() {
  return (
    <Routes>
      <Route index element={<Dashboard />} />
      <Route path="list" element={<List />} />
      <Route path=":id/*" element={<Record />} />
    </Routes>
  );
}

interface ServiceRow {
  id: number; name: string; type?: string; description?: string; providerId?: number; provider?: string; unitPrice?: number;
  inCatalog: boolean; listings: number; contracts: number; sales: number; valueSold: number; lastSale?: string; active: boolean; created?: string;
}
interface Summary {
  services: number; active: number; types: number; providers: number; inCatalog: number; contracts: number; sales: number;
  valueSold: number; byType: Count[]; byProvider: Count[]; mostContracted: ServiceRow[];
}

/** "TILLING_SERVICE" → "Tilling service"; the stored type codes read better without the trailing "SUPPORT". */
const typeLabel = (t?: string) => (t ? humanize(t.replace(/_SUPPORT$/, '')) : '–');
const DESCRIPTION = 'Agency, advisory, mechanisation, logistics and other services offered on the platform';
const col = createColumnHelper<ServiceRow>();

function Dashboard() {
  const base = useBase();
  const s = useGet<Summary>('/services/summary');
  const d = s.data;
  const columns = useMemo(() => [
    col.accessor('name', { header: 'Service', meta: { width: '30%' }, cell: (c) => <AppLink base={base} id={c.row.original.id} strong>{c.getValue()}</AppLink> }),
    col.accessor((r) => typeLabel(r.type), { id: 'type', header: 'Type', meta: { width: '20%' } }),
    col.accessor((r) => r.provider ?? '–', { id: 'provider', header: 'Provider', meta: { width: '26%' } }),
    col.accessor('contracts', { header: 'Contracts', meta: { width: '11%', align: 'right' } }),
    col.accessor('listings', { header: 'Listings', meta: { width: '11%', align: 'right' } }),
  ], [base]);
  return (
    <Page>
      <PageHeader title="Services" description={DESCRIPTION} beside={<AppViews name="Services" />} />
      {s.isError && <Text c="red">Could not load the dashboard: {(s.error as Error).message}</Text>}
      <div style={{ flex: '0 0 auto', display: 'grid', gridTemplateColumns: 'repeat(auto-fit, minmax(128px, 1fr))', gap: 12 }}>
        <FigureTile label="Services" value={fmtCount(d?.services)} note={d ? `${fmtCount(d.active)} active` : undefined} to={`${base}/list`} />
        <FigureTile label="Types" value={fmtCount(d?.types)} />
        <FigureTile label="Providers" value={fmtCount(d?.providers)} note={d ? `${fmtCount(d.inCatalog)} in the catalogue` : undefined} />
        <FigureTile label="Contracts" value={fmtCount(d?.contracts)} note="for a service" />
        <FigureTile label="Sold at outlets" value={d ? formatMoneyShort(d.valueSold) : '…'} note={d ? `${fmtCount(d.sales)} sales` : undefined} mono />
      </div>
      <div style={{ flex: '0 0 auto', display: 'grid', gridTemplateColumns: 'repeat(auto-fit, minmax(250px, 1fr))', gap: 12 }}>
        <ChartPanel title="Services by type">
          <BarList bars={d?.byType.map((t) => ({ label: typeLabel(t.key), count: t.count, to: t.key ? `${base}/list?type=${t.key}` : undefined }))} max={8} otherNoun="types" />
        </ChartPanel>
        <ChartPanel title="Services by provider">
          <BarList bars={d?.byProvider.map((t) => ({ label: t.label, count: t.count, to: t.key ? `${base}/list?provider=${t.key}` : undefined }))} max={8} otherNoun="providers" />
        </ChartPanel>
      </div>
      <DataTable label="Most contracted" isActive={(r) => r.active} data={d?.mostContracted ?? []} columns={columns} getRowId={(r) => String(r.id)}
                 loading={s.isLoading} footer="10 services with the most contracts" />
    </Page>
  );
}

function List() {
  const navigate = useNavigate();
  const base = useBase();
  const { values, search, page, selected, typed, setTyped, update } = useListState(['type', 'provider', 'status']);
  const status = values.status || 'all';
  const list = useGet<Paged<ServiceRow>>(`/services?${query({ search, type: values.type, provider: values.provider,
    status: status === 'all' ? undefined : status, offset: page * 100, limit: 100 })}`);
  const options = useGet<{ types: { key: string; name: string }[]; providers: { key: string; name: string }[] }>('/services/options');
  const columns = useMemo(() => [
    col.accessor('name', {
      header: 'Service · provider', meta: { width: '38%' },
      cell: (c) => <div style={{ minWidth: 0 }}><b>{c.getValue()}</b><div style={subText}>{c.row.original.provider ?? '–'}</div></div>,
    }),
    col.accessor((r) => typeLabel(r.type), { id: 'type', header: 'Type', meta: { width: '18%' } }),
    col.accessor('unitPrice', { header: 'Price', meta: { width: '12%', align: 'right', mono: true, nowrap: true }, cell: (c) => (c.getValue() ? formatMoney(c.getValue()) : '–') }),
    col.accessor('contracts', { header: 'Contracts', meta: { width: '10%', align: 'right' } }),
    col.accessor('listings', { header: 'Listings', meta: { width: '9%', align: 'right' } }),
    col.accessor('created', { header: 'Since', meta: { width: '11%', nowrap: true }, cell: (c) => formatDate(c.getValue()) }),
  ], []);
  const total = list.data?.total ?? 0;
  const to = Math.min(total, (page + 1) * 100);
  return (
    <Page>
      <PageHeader title="Services" description={DESCRIPTION} beside={<AppViews name="Services" />} />
      <FilterBar>
        <TextInput value={typed} onChange={(e) => setTyped(e.currentTarget.value)} placeholder="Name or provider" leftSection={<IconSearch size={15} />} w={210}
                   aria-label="Search services" rightSection={typed ? <IconX size={14} style={{ cursor: 'pointer' }} onClick={() => setTyped('')} aria-label="Clear search" /> : null} />
        <Select placeholder="Any type" value={values.type || null} clearable w={190} aria-label="Type"
                data={(options.data?.types ?? []).map((o) => ({ value: o.key, label: typeLabel(o.key) }))} onChange={(v) => update({ type: v, page: null })} />
        <Select placeholder="Any provider" value={values.provider || null} clearable searchable w={200} aria-label="Provider"
                data={(options.data?.providers ?? []).map((o) => ({ value: o.key, label: o.name }))} onChange={(v) => update({ provider: v, page: null })} />
        <SegmentedControl size="xs" value={status} onChange={(v) => update({ status: v === 'all' ? null : v, page: null })}
                          data={[{ label: 'All', value: 'all' }, { label: 'Active', value: 'active' }, { label: 'Inactive', value: 'inactive' }]} />
        <div style={{ marginLeft: 'auto' }}>
          <FormDialog mode="create" title="Add a service" path="/services" submitLabel="Add service"
                      fields={[{ name: 'name', label: 'Name', required: true }, { name: 'description', label: 'Description', kind: 'textarea' },
                               { name: 'type', label: 'Type', kind: 'select', options: 'serviceTypes', required: true },
                               { name: 'providerId', label: 'Provider', kind: 'select', options: 'organizations', required: true },
                               { name: 'unitPrice', label: 'Price', kind: 'money' }]}
                      onSaved={(r) => navigate(`${base}/${(r as { id: number }).id}`)}
                      trigger={(open) => <Button size="compact-sm" color="navy.8" onClick={open}>Add service</Button>} />
        </div>
      </FilterBar>
      <div style={{ flex: 1, minHeight: 0, display: 'flex', gap: 12 }}>
        <DataTable label="Services" isActive={(r) => r.active} data={list.data?.rows ?? []} columns={columns} getRowId={(r) => String(r.id)}
                   loading={list.isLoading} selectedId={selected !== undefined ? String(selected) : undefined} onRowClick={(r) => update({ selected: String(r.id) })}
                   emptyMessage="No services match." footer={list.isError ? `Could not load: ${(list.error as Error).message}` : `Rows ${total ? page * 100 + 1 : 0}–${to} of ${total}`}
                   footerRight={<Group gap={4}>
                     <Button size="compact-xs" variant="subtle" disabled={page === 0} onClick={() => update({ page: page > 1 ? String(page - 1) : null })}>‹ Previous</Button>
                     <Button size="compact-xs" variant="subtle" disabled={to >= total} onClick={() => update({ page: String(page + 1) })}>Next ›</Button>
                   </Group>} />
        {selected !== undefined && <QuickView id={selected} onClose={() => update({ selected: null })} />}
      </div>
    </Page>
  );
}

interface ServiceRecord { service: ServiceRow; farmers: number }

function QuickView({ id, onClose }: { id: number; onClose: () => void }) {
  const base = useBase();
  const r = useGet<ServiceRecord>(`/services/${id}`);
  const s = r.data?.service;
  return (
    <Paper withBorder p="md" w={300} style={{ flex: '0 0 300px', overflowY: 'auto' }} aria-label="Quick view">
      {r.isError && <Text c="red">{(r.error as Error).message}</Text>}
      {s && (
        <Stack gap="sm">
          <Group justify="space-between" align="flex-start" wrap="nowrap">
            <div><Text fw={700} fz={16}>{s.name}</Text><Text fz={12} c="dimmed">{typeLabel(s.type)}</Text></div>
            <Button variant="subtle" color="gray" size="compact-sm" onClick={onClose} aria-label="Close quick view"><IconX size={16} /></Button>
          </Group>
          <ActiveChip active={s.active} />
          <Text fz={13}><Text span c="dimmed">Provider </Text>{s.provider ?? '–'}</Text>
          <Text fz={13}><Text span c="dimmed">Price </Text>{s.unitPrice ? formatMoney(s.unitPrice) : '–'}</Text>
          <Text fz={13}><Text span c="dimmed">Contracts </Text>{s.contracts} · <Text span c="dimmed">Listings </Text>{s.listings}</Text>
          {s.description && <Text fz={13} c="dimmed">{s.description}</Text>}
          <Button component={Link} to={`${base}/${id}`} color="navy.8" fullWidth>Open record</Button>
        </Stack>
      )}
    </Paper>
  );
}

function Record() {
  const base = useBase();
  const id = Number(useParams().id);
  const links = useLinks();
  const r = useGet<ServiceRecord>(Number.isFinite(id) ? `/services/${id}` : undefined);
  const s = r.data?.service;
  if (r.isError) return <Page><Text c="dimmed">{(r.error as Error).message}. <Anchor component={Link} to={`${base}/list`}>Back to the list</Anchor></Text></Page>;
  return (
    <Page>
      <RecordHeader backTo={`${base}/list`} backLabel="Services" title={s?.name ?? 'Loading…'} status={s && <ActiveChip active={s.active} />}
        actions={s && <FormDialog mode="edit" title={`Edit ${s.name}`} path={`/services/${id}`}
                                  fields={[{ name: 'serviceName', label: 'Name', required: true }, { name: 'serviceDescription', label: 'Description', kind: 'textarea' },
                                           { name: 'servicesType', label: 'Type', kind: 'select', options: 'serviceTypes', required: true },
                                           { name: 'unitPrice', label: 'Price', kind: 'money' }, { name: 'inCatalog', label: 'In the catalogue', kind: 'switch' },
                                           { name: 'active', label: 'Active', kind: 'switch' }]}
                                  initial={{ serviceName: s.name, serviceDescription: s.description ?? '', servicesType: s.type ?? '', unitPrice: s.unitPrice ?? '',
                                             inCatalog: s.inCatalog, active: s.active }} />}
        facts={s && <>{typeLabel(s.type)} · provided by <AppLink base={links.organizations} id={s.providerId}>{s.provider ?? '–'}</AppLink> · since {formatDate(s.created)}</>}
        figures={<>
          <Figure label="Price" value={s?.unitPrice ? formatMoney(s.unitPrice) : '–'} mono />
          <Figure label="Catalogue listings" value={s ? String(s.listings) : '…'} />
          <Figure label="Contracts" value={s ? String(s.contracts) : '…'} />
          <Figure label="Sold at outlets" value={s ? formatMoneyShort(s.valueSold) : '…'} mono />
          <Figure label="Beneficiaries served" value={r.data ? fmtCount(r.data.farmers) : '…'} />
        </>} />
      <RecordTabs base={`${base}/${id}`} tabs={[{ path: '', label: 'Details' }, { path: 'providers', label: 'Catalogue' },
        { path: 'contracts', label: 'Contracts' }, { path: 'sales', label: 'Sales' }]} />
      <Routes>
        <Route index element={s ? <DetailList items={[
          ['Service', s.name], ['Type', typeLabel(s.type)], ['Description', s.description || '–'], ['Provider', s.provider ?? '–'],
          ['Price', s.unitPrice ? formatMoney(s.unitPrice) : '–', true], ['In the catalogue', s.inCatalog ? 'Yes' : 'No'],
          ['Catalogue listings', String(s.listings)], ['Contracts', String(s.contracts)], ['Sales at outlets', fmtCount(s.sales)],
          ['Value sold', formatMoney(s.valueSold), true], ['Last sale', formatDate(s.lastSale)], ['Added', formatDate(s.created)],
          ['Status', s.active ? 'Active' : 'Inactive'],
        ]} /> : null} />
        <Route path="providers" element={<Providers id={id} />} />
        <Route path="contracts" element={<Contracts id={id} />} />
        <Route path="sales" element={<Sales id={id} />} />
      </Routes>
    </Page>
  );
}

interface Listing { id: number; organizationId?: number; organization?: string; organizationType?: string; cost?: number; volume?: number; register?: string; active: boolean; listed?: string }
const listingCol = createColumnHelper<Listing>();

function Providers({ id }: { id: number }) {
  const q = useGet<Listing[]>(`/services/${id}/providers`);
  const links = useLinks();
  const columns = useMemo(() => [
    listingCol.accessor((l) => l.organization ?? '–', { id: 'org', header: 'Organisation', meta: { width: '34%' }, cell: (c) => <AppLink base={links.organizations} id={c.row.original.organizationId} strong>{c.getValue()}</AppLink> }),
    listingCol.accessor((l) => humanize(l.organizationType), { id: 'type', header: 'Organisation type', meta: { width: '18%' } }),
    listingCol.accessor('cost', { header: 'Cost (K)', meta: { width: '13%', align: 'right', mono: true }, cell: (c) => formatMoney(c.getValue(), false) }),
    listingCol.accessor('volume', { header: 'Volume', meta: { width: '11%', align: 'right', mono: true }, cell: (c) => fmtNumber(c.getValue()) }),
    listingCol.accessor((l) => humanize(l.register), { id: 'register', header: 'Register', meta: { width: '12%' } }),
    listingCol.accessor('listed', { header: 'Listed', meta: { width: '10%', nowrap: true }, cell: (c) => formatDate(c.getValue()) }),
    listingCol.display({
      id: 'edit', header: '', meta: { width: '4%' },
      cell: (c) => <FormDialog mode="edit" title={`Listing: ${c.row.original.organization ?? ''}`} path={`/services/catalog/${c.row.original.id}`}
                               fields={[{ name: 'serviceCost', label: 'Cost', kind: 'money' }, { name: 'purchaseVolume', label: 'Volume', kind: 'number' },
                                        { name: 'active', label: 'Listed (active)', kind: 'switch' }]}
                               initial={{ serviceCost: c.row.original.cost ?? '', purchaseVolume: c.row.original.volume ?? '', active: c.row.original.active }}
                               trigger={(open) => <ActionIcon variant="subtle" color="gray" size="sm" onClick={(e) => { e.stopPropagation(); open(); }} aria-label="Change listing"><IconPencil size={14} /></ActionIcon>} />,
    }),
  ], [links.organizations]);
  return <DataTable label="Catalogue listings" isActive={(r) => r.active} data={q.data ?? []} columns={columns} getRowId={(l) => String(l.id)} loading={q.isLoading}
                    footer={`${q.data?.length ?? 0} listings`} emptyMessage="No organisation lists this service in the catalogue." />;
}

interface ContractLink { contractId: number; number?: string; contractType?: string; clientId?: number; client?: string; contractorId?: number; contractor?: string; unitPrice?: number; status?: string; active: boolean; effective?: string }
const contractCol = createColumnHelper<ContractLink>();

function Contracts({ id }: { id: number }) {
  const q = useGet<ContractLink[]>(`/services/${id}/contracts`);
  const links = useLinks();
  const columns = useMemo(() => [
    contractCol.accessor((c) => c.number ?? `Contract ${c.contractId}`, { id: 'number', header: 'Contract', meta: { width: '15%', mono: true, nowrap: true }, cell: (c) => <AppLink base={links.contracts} id={c.row.original.contractId} strong>{c.getValue()}</AppLink> }),
    contractCol.accessor((c) => c.contractor ?? '–', { id: 'contractor', header: 'Contractor', meta: { width: '24%' }, cell: (c) => <AppLink base={links.organizations} id={c.row.original.contractorId}>{c.getValue()}</AppLink> }),
    contractCol.accessor((c) => c.client ?? '–', { id: 'client', header: 'Client', meta: { width: '24%' }, cell: (c) => <AppLink base={links.organizations} id={c.row.original.clientId}>{c.getValue()}</AppLink> }),
    contractCol.accessor('unitPrice', { header: 'Price (K)', meta: { width: '11%', align: 'right', mono: true }, cell: (c) => formatMoney(c.getValue(), false) }),
    contractCol.accessor('effective', { header: 'Effective', meta: { width: '12%', nowrap: true }, cell: (c) => formatDate(c.getValue()) }),
    contractCol.accessor((c) => humanize(c.status), { id: 'status', header: 'Status', meta: { width: '12%' } }),
  ], [links.contracts, links.organizations]);
  return <DataTable label="Contracts" isActive={(r) => r.active} data={q.data ?? []} columns={columns} getRowId={(c) => String(c.contractId)} loading={q.isLoading}
                    footer={`${q.data?.length ?? 0} contracts`} emptyMessage="No contracts you can see are for this service." />;
}

interface Sale { id: number; transactionId: number; time?: string; farmerId?: number; farmer?: string; providerId?: number; provider?: string; locationId?: number; location?: string; quantity: number; value: number; status?: string }
const saleCol = createColumnHelper<Sale>();

function Sales({ id }: { id: number }) {
  const { q, footer, footerRight } = usePaged<Sale>(`/services/${id}/sales`);
  const links = useLinks();
  const columns = useMemo(() => [
    saleCol.accessor('time', { header: 'Date', meta: { width: '12%', nowrap: true }, cell: (c) => formatDate(c.getValue()) }),
    saleCol.accessor('transactionId', { header: 'Sale', meta: { width: '9%', mono: true } }),
    saleCol.accessor((s) => s.farmer || '–', { id: 'farmer', header: 'Beneficiary', meta: { width: '22%' }, cell: (c) => <AppLink base={links.farmers} id={c.row.original.farmerId}>{c.getValue()}</AppLink> }),
    saleCol.accessor((s) => s.location ?? '–', { id: 'loc', header: 'Outlet', meta: { width: '25%' }, cell: (c) => <AppLink base={links.locations} id={c.row.original.locationId}>{c.getValue()}</AppLink> }),
    saleCol.accessor('quantity', { header: 'Quantity', meta: { width: '9%', align: 'right', mono: true }, cell: (c) => fmtNumber(c.getValue()) }),
    saleCol.accessor('value', { header: 'Value (K)', meta: { width: '11%', align: 'right', mono: true }, cell: (c) => formatMoney(c.getValue(), false) }),
    saleCol.accessor((s) => humanize(s.status), { id: 'status', header: 'Status', meta: { width: '12%' } }),
  ], [links.farmers, links.locations]);
  return <DataTable label="Sales" data={q.data?.rows ?? []} columns={columns} getRowId={(s) => String(s.id)} loading={q.isLoading}
                    footer={footer} footerRight={footerRight} emptyMessage="No sales of this service at outlets." />;
}
