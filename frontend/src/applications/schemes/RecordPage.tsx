import { Anchor, Button, Group, Text, TextInput } from '@mantine/core';
import { useDebouncedValue } from '@mantine/hooks';
import { IconSearch } from '@tabler/icons-react';
import { createColumnHelper } from '@tanstack/react-table';
import { useMemo, useState } from 'react';
import { Link, Route, Routes, useParams } from 'react-router-dom';
import { DataTable } from '@/components/DataTable';
import { LegacyEmbed } from '@/components/LegacyEmbed';
import { FilterBar, Page } from '@/components/Page';
import { DetailList, Figure, mono, RecordHeader, RecordTabs } from '@/components/Record';
import { formatDate, formatMoney, formatMoneyShort, humanize } from '@/lib/format';
import { useAppPath } from '@/shell/appLinks';
import {
  useCommodities, useInputs, useLocations, useScheme, useSchemeFarmers,
  type SchemeCommodity, type SchemeFarmer, type SchemeInput, type SchemeLocation, type SchemeRecord,
} from './api';
import { genderLabel } from '@/applications/farmers/shared';
import { ActiveChip, KindChips, useBase } from './shared';

const LEGACY = '/restricted/admin/schemes';

/** Opens the scheme in the legacy session so the legacy tabs below show this scheme. */
const primeFor = (id: number) => `${LEGACY}/viewSchemeDetails.jsp?schemeId=${id}`;

/** One scheme: header, then its views. Which operational tabs appear depends on the scheme's kinds. */
export function RecordPage() {
  const base = useBase();
  const id = Number(useParams().id);
  const r = useScheme(Number.isFinite(id) ? id : undefined);
  const d = r.data;

  if (r.isError) {
    return <Page><Text c="dimmed">{(r.error as Error).message}. <Anchor component={Link} to={`${base}/list`}>Back to the list</Anchor></Text></Page>;
  }

  const has = (k: string) => !!d?.kinds.includes(k as never);
  const tabs = [
    { path: '', label: 'Details' },
    { path: 'farmers', label: 'Farmers' },
    { path: 'locations', label: 'Locations' },
    ...(has('credit') || has('input-purchase') || has('input-allocation') || (d?.figures.inputs ?? 0) > 0 ? [{ path: 'inputs', label: 'Inputs' }] : []),
    ...(has('commodity-purchase') || (d?.figures.commodities ?? 0) > 0 ? [{ path: 'commodities', label: 'Commodities' }] : []),
    ...(has('input-purchase') ? [{ path: 'input-sales', label: 'Input sales' }] : []),
    ...(has('input-allocation') ? [{ path: 'allocations', label: 'Input allocations' }] : []),
    ...(has('commodity-purchase') ? [{ path: 'purchases', label: 'Commodity purchases' }] : []),
    ...(has('credit') ? [{ path: 'credit', label: 'Credit' }] : []),
    { path: 'dashboard', label: 'Dashboard' },
  ];
  const more = [
    { path: 'participants', label: 'Participants' },
    { path: 'contributions', label: 'Farmer contributions' },
    { path: 'biometrics', label: 'Biometrics' },
    { path: 'configuration', label: 'Configuration' },
  ];
  const legacy = (url: string, title: string) => <LegacyEmbed url={`${LEGACY}/${url}`} title={`${title} (legacy page)`} prime={primeFor(id)} />;

  return (
    <Page>
      <RecordHeader
        backTo={`${base}/list`} backLabel="Schemes"
        title={d?.name ?? 'Loading…'}
        status={d && <Group gap={6}><ActiveChip active={d.active} /><KindChips kinds={d.kinds} /></Group>}
        facts={d && <>{d.code && <span style={mono}>{d.code} · </span>}Owner: {d.owner ?? '–'} · since {formatDate(d.created)}</>}
        figures={<>
          <Figure label="Farmers" value={d ? d.figures.farmers.toLocaleString('en-GB') : '…'} />
          <Figure label="Locations" value={d ? String(d.figures.locations) : '…'} />
          <Figure label="Capital" value={d ? formatMoneyShort(d.capital) : '…'} mono />
          <Figure label="Produce bought" value={d ? formatMoneyShort(d.figures.commodityPurchasesValue) : '…'} mono />
          <Figure label="Last purchase" value={d ? formatDate(d.figures.lastCommodityPurchase) : '…'} />
        </>}
      />
      <RecordTabs base={`${base}/${id}`} tabs={tabs} more={more} />

      <Routes>
        <Route index element={d ? <Details d={d} /> : null} />
        <Route path="farmers" element={<Farmers id={id} />} />
        <Route path="locations" element={<Locations id={id} />} />
        <Route path="inputs" element={<Inputs id={id} />} />
        <Route path="commodities" element={<Commodities id={id} />} />
        <Route path="input-sales" element={legacy('input-sales/sub_selling_inputs.jsp', 'Input sales')} />
        <Route path="allocations" element={legacy(`input-allocations/sub_allocations.jsp?schemeId=${id}`, 'Input allocations')} />
        <Route path="purchases" element={legacy(`purchasing-commodities/sub_purchasing_commodities.jsp?schemeId=${id}`, 'Commodity purchases')} />
        <Route path="credit" element={legacy('card-credit/sub_scheme_card_credit.jsp', 'Scheme credit')} />
        <Route path="dashboard" element={legacy(`dashboard/dashboard.jsp?schemeId=${id}`, 'Scheme dashboard')} />
        <Route path="participants" element={d ? legacy(`participants/schemeParticipants.jsp?schemeOwnerId=${d.ownerId}`, 'Participants') : null} />
        <Route path="contributions" element={legacy('farmer-contributions/sub_scheme_farmer_contributions.jsp', 'Farmer contributions')} />
        <Route path="biometrics" element={legacy('farmer-biometrics/sub_scheme_farmer_biometrics.jsp', 'Biometrics')} />
        <Route path="configuration" element={d ? legacy(`configuration/schemeConfigurations.jsp?schemeId=${id}&schemeName=${encodeURIComponent(d.name)}`, 'Configuration') : null} />
      </Routes>
    </Page>
  );
}

function Details({ d }: { d: SchemeRecord }) {
  return (
    <DetailList items={[
      ['Scheme', d.name],
      ['Code', d.code, true],
      ['Owner', d.owner],
      ['Owner type', humanize(d.ownerType)],
      ['Kind', <KindChips kinds={d.kinds} />],
      ['Scheme type', humanize(d.type)],
      ['Capital', formatMoney(d.capital), true],
      ['Credit amount', formatMoney(d.creditAmount), true],
      ['Farmer visibility', humanize(d.farmerVisibility)],
      ['Payment vouchers', d.autoGeneratePaymentVoucher ? 'Generated automatically' : 'Raised by hand'],
      ['Created', formatDate(d.created)],
      ['Status', d.active ? 'Active' : 'Inactive'],
    ]} />
  );
}

const farmerCol = createColumnHelper<SchemeFarmer>();

function Farmers({ id }: { id: number }) {
  const [typed, setTyped] = useState('');
  const [search] = useDebouncedValue(typed, 350);
  const [page, setPage] = useState(0);
  const q = useSchemeFarmers(id, search, page * 100);
  const farmers = useAppPath('farmers', useParams().module);
  const columns = useMemo(() => [
    farmerCol.accessor('name', {
      header: 'Farmer', meta: { width: '26%' },
      cell: (c) => farmers
        ? <Anchor component={Link} to={`${farmers}/${c.row.original.id}`} fw={600} c="dark.8" underline="hover">{c.getValue() || `Farmer ${c.row.original.id}`}</Anchor>
        : <b>{c.getValue()}</b>,
    }),
    farmerCol.accessor((f) => f.nrc ?? '–', { id: 'nrc', header: 'NRC', meta: { width: '15%', mono: true } }),
    farmerCol.accessor((f) => genderLabel(f.gender), { id: 'gender', header: 'Gender', meta: { width: '10%' } }),
    farmerCol.accessor((f) => f.district ?? f.town ?? '–', { id: 'district', header: 'District', meta: { width: '17%' } }),
    farmerCol.accessor('enrolled', { header: 'Enrolled', meta: { width: '16%', nowrap: true }, cell: (c) => formatDate(c.getValue()) }),
  ], [farmers]);
  const total = q.data?.total ?? 0;
  const to = Math.min(total, (page + 1) * 100);
  return (
    <>
      <FilterBar>
        <TextInput value={typed} onChange={(e) => { setTyped(e.currentTarget.value); setPage(0); }} placeholder="Name or NRC"
                   leftSection={<IconSearch size={15} />} w={260} aria-label="Search the scheme's farmers" />
      </FilterBar>
      <DataTable label="Scheme farmers" isActive={(r) => r.active} data={q.data?.rows ?? []} columns={columns} getRowId={(f) => String(f.id)} loading={q.isLoading}
                 emptyMessage={search ? 'No farmers on this scheme match.' : 'No farmers enrolled on this scheme yet.'}
                 footer={q.isError ? `Could not load: ${(q.error as Error).message}` : `Rows ${total ? page * 100 + 1 : 0}–${to} of ${total.toLocaleString('en-GB')}`}
                 footerRight={
                   <Group gap={4}>
                     <Button size="compact-xs" variant="subtle" disabled={page === 0} onClick={() => setPage(page - 1)}>‹ Previous</Button>
                     <Button size="compact-xs" variant="subtle" disabled={to >= total} onClick={() => setPage(page + 1)}>Next ›</Button>
                   </Group>
                 } />
    </>
  );
}

const locationCol = createColumnHelper<SchemeLocation>();

function Locations({ id }: { id: number }) {
  const q = useLocations(id);
  const columns = useMemo(() => [
    locationCol.accessor('name', { header: 'Location', meta: { width: '28%' }, cell: (c) => <b>{c.getValue()}</b> }),
    locationCol.accessor((l) => humanize(l.type), { id: 'type', header: 'Type', meta: { width: '16%' } }),
    locationCol.accessor((l) => l.organization ?? '–', { id: 'org', header: 'Organisation', meta: { width: '26%' } }),
    locationCol.accessor((l) => l.town ?? '–', { id: 'town', header: 'Town', meta: { width: '15%' } }),
  ], []);
  return (
    <DataTable label="Scheme locations" isActive={(r) => r.active} data={q.data ?? []} columns={columns} getRowId={(l) => String(l.id)} loading={q.isLoading}
               footer={q.isError ? `Could not load: ${(q.error as Error).message}` : `${q.data?.length ?? 0} locations`}
               emptyMessage="No locations are linked to this scheme." />
  );
}

const inputCol = createColumnHelper<SchemeInput>();

function Inputs({ id }: { id: number }) {
  const q = useInputs(id);
  const columns = useMemo(() => [
    inputCol.accessor((i) => i.name ?? `Input ${i.inputId}`, { id: 'name', header: 'Input', meta: { width: '40%' }, cell: (c) => <b>{c.getValue()}</b> }),
    inputCol.accessor('allocation', { header: 'Allocation per farmer', meta: { width: '18%', align: 'right' }, cell: (c) => Number(c.getValue()).toLocaleString('en-GB') }),
    inputCol.accessor('cost', { header: 'Scheme cost (K)', meta: { width: '16%', align: 'right', mono: true }, cell: (c) => formatMoney(c.getValue(), false) }),
    inputCol.accessor('added', { header: 'Added', meta: { width: '13%', nowrap: true }, cell: (c) => formatDate(c.getValue()) }),
  ], []);
  return (
    <DataTable label="Scheme inputs" isActive={(r) => r.active} data={q.data ?? []} columns={columns} getRowId={(i) => String(i.id)} loading={q.isLoading}
               footer={q.isError ? `Could not load: ${(q.error as Error).message}` : `${q.data?.length ?? 0} inputs`}
               emptyMessage="No inputs are set up for this scheme." />
  );
}

const commodityCol = createColumnHelper<SchemeCommodity>();

function Commodities({ id }: { id: number }) {
  const q = useCommodities(id);
  const columns = useMemo(() => [
    commodityCol.accessor((c) => c.name ?? `Commodity ${c.commodityId}`, { id: 'name', header: 'Commodity', meta: { width: '44%' }, cell: (c) => <b>{c.getValue()}</b> }),
    commodityCol.accessor('price', { header: 'Purchase price (K)', meta: { width: '20%', align: 'right', mono: true }, cell: (c) => formatMoney(c.getValue(), false) }),
    commodityCol.accessor('added', { header: 'Added', meta: { width: '18%', nowrap: true }, cell: (c) => formatDate(c.getValue()) }),
  ], []);
  return (
    <DataTable label="Scheme commodities" isActive={(r) => r.active} data={q.data ?? []} columns={columns} getRowId={(c) => String(c.id)} loading={q.isLoading}
               footer={q.isError ? `Could not load: ${(q.error as Error).message}` : `${q.data?.length ?? 0} commodities`}
               emptyMessage="No commodities are set up for this scheme." />
  );
}
