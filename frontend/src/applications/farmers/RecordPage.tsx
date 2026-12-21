import { Alert, Anchor, Button, Group, SimpleGrid, Text } from '@mantine/core';
import { useMutation, useQueryClient } from '@tanstack/react-query';
import { createColumnHelper } from '@tanstack/react-table';
import { useMemo } from 'react';
import { Link, Route, Routes, useParams } from 'react-router-dom';
import { DataTable } from '@/components/DataTable';
import { api } from '@/api/client';
import { BarList, ChartPanel } from '@/components/Charts';
import { FormDialog, type Field } from '@/components/FormDialog';
import { Page } from '@/components/Page';
import { DetailList, Figure, mono, RecordHeader, RecordTabs } from '@/components/Record';
import { StatusChip } from '@/components/StatusChip';
import { formatDate, formatMoney, formatMoneyShort, formatQuantity, humanize } from '@/lib/format';
import { useAppPath } from '@/shell/appLinks';
import {
  useAccount, useActivity, useAssets, useCards, useFarmer, usePurchases, useSales, useSchemes,
  type AccountLine, type Asset, type Card, type FarmerRecord, type Purchase, type Sale, type SchemeMembership,
} from './api';
import { ActiveChip, genderLabel, useBase } from './shared';

/** Registration apps store placeholders such as "Unknown" or "N/A" in empty fields. */
const known = (v?: string | null) => (v && !/^(unknown|n\/?a|none|null|-+)$/i.test(v.trim()) ? v : undefined);

const TABS = [
  { path: '', label: 'Profile' },
  { path: 'purchases', label: 'Purchases' },
  { path: 'sales', label: 'Sales' },
  { path: 'schemes', label: 'Schemes' },
  { path: 'cards', label: 'Cards' },
  { path: 'assets', label: 'Assets' },
  { path: 'activity', label: 'Activity' },
  { path: 'account', label: 'Wallet' },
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
        backTo={`${base}/list`} backLabel="Beneficiaries"
        title={d ? d.name || `Beneficiary ${d.id}` : 'Loading…'}
        status={d && <Group gap={6}><ActiveChip active={d.active} />{d.verified ? <StatusChip label="Verified" tone="good" /> : <StatusChip label="Pre-registered" tone="neutral" />}</Group>}
        actions={d && <FormDialog mode="edit" title={`Edit ${d.name || 'farmer'}`} path={`/farmers/${id}`} fields={EDIT_FIELDS}
                                  initial={{ salutation: known(d.salutation) ?? '', firstName: d.firstName ?? '', lastName: d.lastName ?? '', NRC: d.nrc ?? '',
                                             gender: d.gender ?? '', DOB: d.dateOfBirth?.slice(0, 10) ?? '', coopId: d.coopId ?? '',
                                             email: known(d.email) ?? '', address: known(d.address) ?? '', town: d.townId != null ? String(d.townId) : '', active: d.active }} />}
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
        <Route path="activity" element={<Activity id={id} />} />
        <Route path="account" element={<Wallet id={id} />} />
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
        ['Town', [...new Set([d.town, d.district, d.province].filter(Boolean))].join(', ') || '–'],
        ['Registered at', d.registeredAt],
        ['Registered', formatDate(d.registered)],
        ['Verification', d.verified
          ? `Verified at a POS${d.verifiedOn ? ` on ${formatDate(d.verifiedOn)}` : ''}${d.fingerprints ? ` · ${d.fingerprints} fingerprint record${d.fingerprints === 1 ? '' : 's'}` : ''}`
          : 'Pre-registered: awaiting NRC check, photos and fingerprints at a POS'],
      ]} />
      <Phones d={d} />
      <DataTable label="Member organisations" isActive={(r) => r.active} data={d.organizations} columns={columns} getRowId={(o) => String(o.organizationId)}
                 footer={`${d.organizations.length} organisation${d.organizations.length === 1 ? '' : 's'}`}
                 emptyMessage="Not a member of any organisation." />
    </>
  );
}

export const GENDERS = [{ value: 'Male', label: 'Male' }, { value: 'Female', label: 'Female' }];

const EDIT_FIELDS: Field[] = [
  { name: 'salutation', label: 'Title', placeholder: 'Mr, Mrs, Ms…' },
  { name: 'firstName', label: 'First name', required: true },
  { name: 'lastName', label: 'Last name', required: true },
  { name: 'NRC', label: 'NRC', required: true, placeholder: '123456/12/1' },
  { name: 'gender', label: 'Gender', kind: 'select', options: GENDERS, required: true },
  { name: 'DOB', label: 'Date of birth', kind: 'date' },
  { name: 'coopId', label: 'Co-operative member number' },
  { name: 'email', label: 'Email' },
  { name: 'address', label: 'Address' },
  { name: 'town', label: 'Town', kind: 'select', options: 'towns', required: true },
  { name: 'active', label: 'Active', kind: 'switch', description: 'Administrators only' },
];

type Phone = FarmerRecord['phones'][number];
const phoneCol = createColumnHelper<Phone>();

/** The farmer's mobile numbers: one is primary (used for payments and messages); numbers can be added or switched off. */
function Phones({ d }: { d: FarmerRecord }) {
  const qc = useQueryClient();
  const change = useMutation({
    mutationFn: ({ phone, values }: { phone: number; values: Record<string, boolean> }) => api.put(`/farmers/${d.id}/phones/${phone}`, values),
    onSuccess: () => qc.invalidateQueries(),
  });
  const columns = useMemo(() => [
    phoneCol.accessor('number', { header: 'Number', meta: { width: '24%', mono: true }, cell: (c) => <b>{c.getValue()}</b> }),
    phoneCol.accessor((p) => (p.primary ? 'Primary' : ''), { id: 'primary', header: 'Use', meta: { width: '16%' },
      cell: (c) => (c.getValue() ? <StatusChip label="Primary" tone="good" /> : '–') }),
    phoneCol.accessor('added', { header: 'Added', meta: { width: '18%', nowrap: true }, cell: (c) => formatDate(c.getValue()) }),
    phoneCol.display({ id: 'actions', header: '', meta: { width: '42%', align: 'right' }, cell: (c) => {
      const p = c.row.original;
      return (
        <Group gap={6} justify="flex-end" wrap="nowrap">
          {!p.primary && <Button size="compact-xs" variant="light" color="navy.8" loading={change.isPending}
                                 onClick={() => change.mutate({ phone: p.id, values: { primary: true } })}>Make primary</Button>}
          {!p.primary && <Button size="compact-xs" variant="subtle" color={p.active ? 'red' : 'green'} loading={change.isPending}
                                 onClick={() => change.mutate({ phone: p.id, values: { active: !p.active } })}>{p.active ? 'Switch off' : 'Switch on'}</Button>}
        </Group>
      );
    } }),
  ], [change]);
  return (
    <>
      {change.isError && <Alert color="red" variant="light" mb="xs">{(change.error as Error).message}</Alert>}
      <DataTable label="Mobile numbers" isActive={(p) => p.active} data={d.phones} columns={columns} getRowId={(p) => String(p.id)}
                 footer={`${d.phones.length} number${d.phones.length === 1 ? '' : 's'}`}
                 footerRight={<FormDialog mode="create" title="Add a mobile number" path={`/farmers/${d.id}/phones`} submitLabel="Add number"
                                          fields={[{ name: 'phone', label: 'Mobile number', required: true, placeholder: '0971234567' },
                                                   { name: 'primary', label: 'Make this the primary number', kind: 'switch' }]} />}
                 emptyMessage="No mobile number recorded." />
    </>
  );
}

/** Inputs bought and produce sold, year by year (replaces the legacy dashboard). */
function Activity({ id }: { id: number }) {
  const q = useActivity(id);
  const years = [...(q.data ?? [])].reverse();
  const bought = years.filter((y) => Number(y.inputsBought) > 0);
  const sold = years.filter((y) => Number(y.produceSold) > 0);
  if (q.isError) return <Text c="dimmed">Could not load: {(q.error as Error).message}</Text>;
  return (
    <SimpleGrid cols={{ base: 1, md: 2 }}>
      <ChartPanel title="Inputs bought, by year">
        <BarList bars={bought.map((y) => ({ label: `${y.year} · ${y.purchases} purchase${y.purchases === 1 ? '' : 's'}`, count: Number(y.inputsBought) }))}
                 max={12} format={(v) => formatMoneyShort(v)} empty={q.isLoading ? 'Loading…' : 'No input purchases recorded.'} />
      </ChartPanel>
      <ChartPanel title="Produce sold, by year">
        <BarList bars={sold.map((y) => ({ label: `${y.year} · ${y.sales} deliver${y.sales === 1 ? 'y' : 'ies'}`, count: Number(y.produceSold) }))}
                 max={12} format={(v) => formatMoneyShort(v)} empty={q.isLoading ? 'Loading…' : 'No produce sales recorded.'} />
      </ChartPanel>
    </SimpleGrid>
  );
}

const walletCol = createColumnHelper<AccountLine>();

/** The farmer's wallet (savings account in the core banking system), read through the platform. */
function Wallet({ id }: { id: number }) {
  const q = useAccount(id);
  const columns = useMemo(() => [
    walletCol.accessor('date', { header: 'Date', meta: { width: '18%', nowrap: true }, cell: (c) => formatDate(c.getValue()) }),
    walletCol.accessor('type', { header: 'Type', meta: { width: '22%' } }),
    walletCol.accessor('amount', { header: 'Amount (K)', meta: { width: '20%', align: 'right', mono: true }, cell: (c) => formatMoney(c.getValue(), false) }),
    walletCol.accessor('balance', { header: 'Balance (K)', meta: { width: '20%', align: 'right', mono: true }, cell: (c) => formatMoney(c.getValue(), false) }),
    walletCol.accessor((l) => (l.reversed ? 'Reversed' : 'Posted'), { id: 'state', header: 'Status', meta: { width: '20%' },
      cell: (c) => <StatusChip label={c.getValue()} tone={c.getValue() === 'Posted' ? 'good' : 'bad'} /> }),
  ], []);
  const a = q.data;
  if (a && a.status === 'NOT_REGISTERED') return <Text c="dimmed">This beneficiary has no wallet account.</Text>;
  if (a && a.status === 'UNAVAILABLE') return <Alert color="yellow" variant="light">The wallet service could not be reached{a.message ? `: ${a.message}` : ''}.</Alert>;
  return (
    <DataTable label="Wallet transactions" isActive={(l) => !l.reversed} data={a?.lines ?? []} columns={columns} getRowId={(l) => String(l.id)} loading={q.isLoading}
               footer={a ? `Account ${a.accountNumber ?? '–'} · ${a.lines.length} transactions · balance ${formatMoney(a.balance)}` : undefined}
               emptyMessage="No transactions on this account." />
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
               emptyMessage="This beneficiary has not bought inputs at a retail outlet." />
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
               emptyMessage="This beneficiary has not sold produce through SMEDS." />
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
               emptyMessage="This beneficiary is not on any scheme." />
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
               emptyMessage="No card has been issued to this beneficiary." />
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
               emptyMessage="No production assets recorded for this beneficiary." />
  );
}
