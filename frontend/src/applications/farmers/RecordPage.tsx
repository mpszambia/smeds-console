import { Anchor, Button, Text } from '@mantine/core';
import { IconPencil } from '@tabler/icons-react';
import { createColumnHelper } from '@tanstack/react-table';
import { useMemo } from 'react';
import { Link, Route, Routes, useParams } from 'react-router-dom';
import { DataTable } from '@/components/DataTable';
import { LegacyEmbed } from '@/components/LegacyEmbed';
import { Page } from '@/components/Page';
import { DetailList, Figure, mono, RecordHeader, RecordTabs } from '@/components/Record';
import { StatusChip } from '@/components/StatusChip';
import { formatDate, formatMoney, formatMoneyShort, formatQuantity, humanize } from '@/lib/format';
import { useAppPath } from '@/shell/appLinks';
import {
  useAssets, useCards, useFarmer, usePurchases, useSales, useSchemes,
  type Asset, type Card, type FarmerRecord, type Purchase, type Sale, type SchemeMembership,
} from './api';
import { ActiveChip, genderLabel, useBase } from './shared';

const LEGACY = '/restricted/admin/farmers/population';

/** Registration apps store placeholders such as "Unknown" or "N/A" in empty fields. */
const known = (v?: string | null) => (v && !/^(unknown|n\/?a|none|null|-+)$/i.test(v.trim()) ? v : undefined);

const TABS = [
  { path: '', label: 'Profile' },
  { path: 'purchases', label: 'Purchases' },
  { path: 'sales', label: 'Sales' },
  { path: 'schemes', label: 'Schemes' },
  { path: 'cards', label: 'Cards' },
  { path: 'assets', label: 'Assets' },
  { path: 'account', label: 'Account' },
  { path: 'dashboard', label: 'Dashboard' },
];

/** One farmer: header with figures, then a tab per view, each with its own address. */
export function RecordPage() {
  const base = useBase();
  const id = Number(useParams().id);
  const r = useFarmer(Number.isFinite(id) ? id : undefined);
  const d = r.data;

  if (r.isError) {
    return <Page><Text c="dimmed">{(r.error as Error).message}. <Anchor component={Link} to={`${base}/list`}>Back to the list</Anchor></Text></Page>;
  }
  const phone = d?.phones.find((p) => p.active) ?? d?.phones[0];

  return (
    <Page>
      <RecordHeader
        backTo={`${base}/list`} backLabel="Farmers"
        title={d ? d.name || `Farmer ${d.id}` : 'Loading…'}
        status={d && <ActiveChip active={d.active} />}
        actions={d && <Button component={Link} to={`${base}/${id}/edit`} size="compact-sm" variant="default" leftSection={<IconPencil size={14} />}>Edit details</Button>}
        facts={d && (
          <>
            {d.nrc && <span style={mono}>NRC {d.nrc} · </span>}
            {genderLabel(d.gender)}
            {d.district || d.town ? ` · ${[d.town, d.district].filter(Boolean).join(', ')}` : ''}
            {phone ? <> · <span style={mono}>{phone.number}</span></> : ''}
          </>
        )}
        figures={<>
          <Figure label="Schemes" value={d ? String(d.figures.schemes) : '…'} />
          <Figure label="Inputs bought" value={d ? formatMoneyShort(d.figures.purchasesValue) : '…'} mono />
          <Figure label="Produce sold" value={d ? formatMoneyShort(d.figures.salesValue) : '…'} mono />
          <Figure label="Last purchase" value={d ? formatDate(d.figures.lastPurchase) : '…'} />
          <Figure label="Cards" value={d ? String(d.figures.cards) : '…'} />
        </>}
      />
      <RecordTabs base={`${base}/${id}`} tabs={TABS} />

      <Routes>
        <Route index element={d ? <Profile d={d} /> : null} />
        <Route path="purchases" element={<Purchases id={id} />} />
        <Route path="sales" element={<Sales id={id} />} />
        <Route path="schemes" element={<Schemes id={id} />} />
        <Route path="cards" element={<Cards id={id} />} />
        <Route path="assets" element={<Assets id={id} />} />
        <Route path="account" element={<LegacyEmbed url={`${LEGACY}/accounts/sub_farmer_accounts.jsp?farmerId=${id}`} title="Account transactions (legacy page)" />} />
        <Route path="dashboard" element={<LegacyEmbed url={`${LEGACY}/dashboard/sub_farmer_dashboard.jsp?farmerId=${id}`} title="Farmer dashboard (legacy page)" />} />
        <Route path="edit" element={<LegacyEmbed url={`${LEGACY}/details/displayFarmerDetails.jsp?farmerId=${id}`} title="Edit farmer (legacy form)" />} />
      </Routes>
    </Page>
  );
}

function Profile({ d }: { d: FarmerRecord }) {
  const orgCol = createColumnHelper<FarmerRecord['organizations'][number]>();
  const columns = useMemo(() => [
    orgCol.accessor('name', { header: 'Organisation', meta: { width: '40%' }, cell: (c) => <b>{c.getValue()}</b> }),
    orgCol.accessor((o) => (o.type ?? '').replace(/_/g, ' ').toLowerCase().replace(/^\w/, (x) => x.toUpperCase()) || '–', { id: 'type', header: 'Type', meta: { width: '22%' } }),
    orgCol.accessor('since', { header: 'Member since', meta: { width: '20%', nowrap: true }, cell: (c) => formatDate(c.getValue()) }),
  ], [orgCol]);
  const phones = d.phones.length === 0 ? '–' : d.phones.map((p) => `${p.number}${p.primary ? ' (primary)' : ''}${p.active ? '' : ' (inactive)'}`).join(', ');
  return (
    <>
      <DetailList items={[
        ['Full name', [known(d.salutation), d.firstName, d.lastName].filter(Boolean).join(' ') || '–'],
        ['NRC', d.nrc, true],
        ['Gender', genderLabel(d.gender)],
        ['Date of birth', formatDate(d.dateOfBirth)],
        ['Mobile', phones, true],
        ['Email', known(d.email)],
        ['Address', known(d.address)],
        ['Town', [d.town, d.district, d.province].filter(Boolean).join(', ') || '–'],
        ['Registered at', d.registeredAt],
        ['Registered', formatDate(d.registered)],
      ]} />
      <DataTable label="Member organisations" isActive={(r) => r.active} data={d.organizations} columns={columns} getRowId={(o) => String(o.organizationId)}
                 footer={`${d.organizations.length} organisation${d.organizations.length === 1 ? '' : 's'}`}
                 emptyMessage="Not a member of any organisation." />
    </>
  );
}

const purchaseCol = createColumnHelper<Purchase>();

function Purchases({ id }: { id: number }) {
  const q = usePurchases(id);
  const retailers = useAppPath('sme-retailers', useParams().module);
  const columns = useMemo(() => [
    purchaseCol.accessor('date', { header: 'Date', meta: { width: '15%', nowrap: true }, cell: (c) => formatDate(c.getValue()) }),
    purchaseCol.accessor((p) => p.retailer ?? '–', {
      id: 'retailer', header: 'SME retailer', meta: { width: '27%' },
      cell: (c) => {
        const p = c.row.original;
        return p.retailerId && retailers
          ? <Anchor component={Link} to={`${retailers}/${p.retailerId}`} fw={600} c="dark.8" underline="hover">{c.getValue()}</Anchor>
          : c.getValue();
      },
    }),
    purchaseCol.accessor((p) => p.outlet ?? '–', { id: 'outlet', header: 'Outlet', meta: { width: '22%' } }),
    purchaseCol.accessor('items', { header: 'Items', meta: { width: '8%', align: 'right' } }),
    purchaseCol.accessor('total', { header: 'Total (K)', meta: { width: '15%', align: 'right', mono: true }, cell: (c) => formatMoney(c.getValue(), false) }),
    purchaseCol.accessor((p) => humanize(p.status), { id: 'status', header: 'Status', meta: { width: '13%' }, cell: (c) => <StatusChip label={c.getValue()} tone="neutral" /> }),
  ], [retailers]);
  const total = (q.data ?? []).reduce((n, p) => n + Number(p.total), 0);
  return (
    <DataTable label="Input purchases" data={q.data ?? []} columns={columns} getRowId={(p) => String(p.id)} loading={q.isLoading}
               footer={q.isError ? `Could not load: ${(q.error as Error).message}` : `${q.data?.length ?? 0} purchases · ${formatMoney(total)}`}
               emptyMessage="This farmer has not bought inputs at a retail outlet." />
  );
}

const saleCol = createColumnHelper<Sale>();

function Sales({ id }: { id: number }) {
  const q = useSales(id);
  const columns = useMemo(() => [
    saleCol.accessor('date', { header: 'Date', meta: { width: '13%', nowrap: true }, cell: (c) => formatDate(c.getValue()) }),
    saleCol.accessor((s) => s.commodity ?? '–', { id: 'commodity', header: 'Commodity', meta: { width: '16%' }, cell: (c) => <b>{c.getValue()}</b> }),
    saleCol.accessor('quantity', { header: 'Quantity', meta: { width: '12%', align: 'right' }, cell: (c) => formatQuantity(c.getValue(), c.row.original.uom ?? '') }),
    saleCol.accessor('price', { header: 'Price', meta: { width: '11%', align: 'right', mono: true }, cell: (c) => formatMoney(c.getValue(), false) }),
    saleCol.accessor('value', { header: 'Value (K)', meta: { width: '13%', align: 'right', mono: true }, cell: (c) => formatMoney(c.getValue(), false) }),
    saleCol.accessor((s) => s.buyer ?? '–', { id: 'buyer', header: 'Buyer', meta: { width: '18%' } }),
    saleCol.accessor((s) => s.buyingPoint ?? '–', { id: 'point', header: 'Buying point', meta: { width: '17%' } }),
    saleCol.accessor((s) => humanize(s.status), { id: 'status', header: 'Status', meta: { width: '12%' } }),
  ], []);
  const total = (q.data ?? []).reduce((n, s) => n + Number(s.value), 0);
  return (
    <DataTable label="Produce sales" data={q.data ?? []} columns={columns} getRowId={(s) => String(s.id)} loading={q.isLoading}
               footer={q.isError ? `Could not load: ${(q.error as Error).message}` : `${q.data?.length ?? 0} deliveries · ${formatMoney(total)}`}
               emptyMessage="This farmer has not sold produce through SMEDS." />
  );
}

const schemeCol = createColumnHelper<SchemeMembership>();

function Schemes({ id }: { id: number }) {
  const q = useSchemes(id);
  const columns = useMemo(() => [
    schemeCol.accessor('name', { header: 'Scheme', meta: { width: '32%' }, cell: (c) => <b>{c.getValue()}</b> }),
    schemeCol.accessor((s) => s.code ?? '–', { id: 'code', header: 'Code', meta: { width: '14%', mono: true } }),
    schemeCol.accessor((s) => s.owner ?? '–', { id: 'owner', header: 'Scheme owner', meta: { width: '26%' } }),
    schemeCol.accessor('capital', { header: 'Capital (K)', meta: { width: '14%', align: 'right', mono: true }, cell: (c) => formatMoney(c.getValue(), false) }),
    schemeCol.accessor('joined', { header: 'Joined', meta: { width: '14%', nowrap: true }, cell: (c) => formatDate(c.getValue()) }),
  ], []);
  return (
    <DataTable label="Schemes" data={q.data ?? []} columns={columns} getRowId={(s) => String(s.schemeId)} loading={q.isLoading}
               footer={q.isError ? `Could not load: ${(q.error as Error).message}` : `${q.data?.length ?? 0} schemes`}
               emptyMessage="This farmer is not on any scheme." />
  );
}

const cardCol = createColumnHelper<Card>();

function Cards({ id }: { id: number }) {
  const q = useCards(id);
  const yes = (v: boolean) => (v ? 'Yes' : 'No');
  const columns = useMemo(() => [
    cardCol.accessor((c) => c.number ?? '–', { id: 'number', header: 'Card number', meta: { width: '20%', mono: true } }),
    cardCol.accessor((c) => c.district ?? '–', { id: 'district', header: 'District', meta: { width: '15%' } }),
    cardCol.accessor('issued', { header: 'Issued', meta: { width: '10%' }, cell: (c) => yes(c.getValue()) }),
    cardCol.accessor((c) => (c.personalData ? 'Personal' : '') + (c.personalData && c.financialData ? ' and ' : '') + (c.financialData ? 'financial' : '') || 'None', { id: 'data', header: 'Data on card', meta: { width: '19%' } }),
    cardCol.accessor((c) => humanize(c.storage), { id: 'storage', header: 'Storage', meta: { width: '12%' } }),
    cardCol.accessor('created', { header: 'Created', meta: { width: '12%', nowrap: true }, cell: (c) => formatDate(c.getValue()) }),
    cardCol.accessor((c) => (c.active && c.valid ? 'Valid' : c.active ? 'Not valid' : 'Inactive'), {
      id: 'state', header: 'Status', meta: { width: '12%' },
      cell: (c) => <StatusChip label={c.getValue()} tone={c.getValue() === 'Valid' ? 'good' : c.getValue() === 'Not valid' ? 'bad' : 'neutral'} />,
    }),
  ], []);
  return (
    <DataTable label="Cards" data={q.data ?? []} columns={columns} getRowId={(c) => String(c.id)} loading={q.isLoading}
               footer={q.isError ? `Could not load: ${(q.error as Error).message}` : `${q.data?.length ?? 0} cards`}
               emptyMessage="No card has been issued to this farmer." />
  );
}

const assetCol = createColumnHelper<Asset>();

function Assets({ id }: { id: number }) {
  const q = useAssets(id);
  const columns = useMemo(() => [
    assetCol.accessor((a) => a.type ?? '–', { id: 'type', header: 'Asset', meta: { width: '26%' }, cell: (c) => <b>{c.getValue()}</b> }),
    assetCol.accessor((a) => a.reference ?? '–', { id: 'ref', header: 'Reference', meta: { width: '20%', mono: true } }),
    assetCol.accessor('units', { header: 'Units', meta: { width: '12%', align: 'right' }, cell: (c) => formatQuantity(c.getValue(), '') }),
    assetCol.accessor((a) => a.location ?? '–', { id: 'location', header: 'Location', meta: { width: '26%' } }),
    assetCol.accessor('registered', { header: 'Registered', meta: { width: '16%', nowrap: true }, cell: (c) => formatDate(c.getValue()) }),
  ], []);
  return (
    <DataTable label="Production assets" data={q.data ?? []} columns={columns} getRowId={(a) => String(a.id)} loading={q.isLoading}
               footer={q.isError ? `Could not load: ${(q.error as Error).message}` : `${q.data?.length ?? 0} assets`}
               emptyMessage="No production assets recorded for this farmer." />
  );
}
