import { Alert, Anchor, Button, Group, Text, TextInput } from '@mantine/core';
import { useDebouncedValue } from '@mantine/hooks';
import { IconSearch } from '@tabler/icons-react';
import { useMutation, useQueryClient } from '@tanstack/react-query';
import { createColumnHelper } from '@tanstack/react-table';
import { useMemo, useState } from 'react';
import { Link, useParams } from 'react-router-dom';
import { api } from '@/api/client';
import { BarList, ChartPanel, MonthBars } from '@/components/Charts';
import { FigureTile } from '@/components/FigureTile';
import { DataTable } from '@/components/DataTable';
import { FormDialog } from '@/components/FormDialog';
import { FilterBar } from '@/components/Page';
import { StatusChip } from '@/components/StatusChip';
import { formatDate, formatMoney, formatMoneyShort, humanize } from '@/lib/format';
import { useAppPath } from '@/shell/appLinks';
import {
  useAllocations, useCardHolders, useContributions, useCredit, useDeposits, useSchemeCommerce, useSchemeDashboard,
  type Allocation, type CardCredit, type CardHolder, type Contribution, type CreditRun, type Deposit,
} from './api';

/**
 * The scheme's operational tabs (input allocations, farmer contributions, biometric cards, credit, dashboard),
 * replacing the legacy pages that were embedded here.
 */

function useCall() {
  const qc = useQueryClient();
  return useMutation({
    mutationFn: ({ method, path, body }: { method: 'put' | 'post'; path: string; body?: unknown }) =>
      method === 'put' ? api.put(path, body) : api.post(path, body),
    onSuccess: () => qc.invalidateQueries(),
  });
}

function FarmerName({ id, name }: { id: number; name?: string }) {
  const farmers = useAppPath('farmers', useParams().module);
  return farmers
    ? <Anchor component={Link} to={`${farmers}/${id}`} fw={600} c="dark.8" underline="hover">{name || `Beneficiary ${id}`}</Anchor>
    : <b>{name || `Beneficiary ${id}`}</b>;
}

function Pager({ total, page, setPage }: { total: number; page: number; setPage: (p: number) => void }) {
  const to = Math.min(total, (page + 1) * 100);
  return (
    <Group gap={4}>
      <Text fz={12} c="dimmed">Rows {total ? page * 100 + 1 : 0}–{to} of {total.toLocaleString('en-GB')}</Text>
      <Button size="compact-xs" variant="subtle" disabled={page === 0} onClick={() => setPage(page - 1)}>‹ Previous</Button>
      <Button size="compact-xs" variant="subtle" disabled={to >= total} onClick={() => setPage(page + 1)}>Next ›</Button>
    </Group>
  );
}

function Search({ value, onChange, placeholder }: { value: string; onChange: (v: string) => void; placeholder: string }) {
  return <TextInput value={value} onChange={(e) => onChange(e.currentTarget.value)} placeholder={placeholder} leftSection={<IconSearch size={15} />} w={280} />;
}

// ---------- input allocations ----------

const allocCol = createColumnHelper<Allocation>();

export function Allocations({ id }: { id: number }) {
  const [typed, setTyped] = useState('');
  const [search] = useDebouncedValue(typed, 350);
  const [page, setPage] = useState(0);
  const q = useAllocations(id, search, page * 100);
  const columns = useMemo(() => [
    allocCol.accessor('farmer', { header: 'Beneficiary', meta: { width: '24%' }, cell: (c) => <FarmerName id={c.row.original.farmerId} name={c.getValue()} /> }),
    allocCol.accessor((a) => a.nrc ?? '–', { id: 'nrc', header: 'NRC', meta: { width: '13%', mono: true } }),
    allocCol.accessor((a) => a.input ?? '–', { id: 'input', header: 'Input', meta: { width: '20%' } }),
    allocCol.accessor('allocated', { header: 'Allocated', meta: { width: '10%', align: 'right' }, cell: (c) => Number(c.getValue()).toLocaleString('en-GB') }),
    allocCol.accessor((a) => Number(a.collected ?? 0), { id: 'collected', header: 'Collected', meta: { width: '10%', align: 'right' }, cell: (c) => c.getValue().toLocaleString('en-GB') }),
    allocCol.accessor((a) => a.collectedAt ?? '–', { id: 'at', header: 'Collected at', meta: { width: '13%' } }),
    allocCol.accessor('lastCollected', { header: 'Last collection', meta: { width: '10%', nowrap: true }, cell: (c) => formatDate(c.getValue()) }),
  ], []);
  return (
    <>
      <FilterBar><Search value={typed} onChange={(v) => { setTyped(v); setPage(0); }} placeholder="Beneficiary, NRC or input" /></FilterBar>
      <DataTable label="Input allocations" data={q.data?.rows ?? []} columns={columns} getRowId={(a) => String(a.id)} loading={q.isLoading}
                 isActive={(a) => Number(a.collected ?? 0) >= Number(a.allocated)}
                 footer={q.isError ? `Could not load: ${(q.error as Error).message}` : 'Green: fully collected'}
                 footerRight={<Pager total={q.data?.total ?? 0} page={page} setPage={setPage} />}
                 emptyMessage={search ? 'No allocations match.' : 'No inputs are allocated to beneficiaries on this scheme.'} />
    </>
  );
}

// ---------- farmer contributions ----------

const depositCol = createColumnHelper<Deposit>();
const contributionCol = createColumnHelper<Contribution>();

const statusTone = (s: string) => (/CONFIRMED|SUCCESS|COMPLETED|CREDITED/.test(s) ? 'good' : /FAILURE|NOT_ON_SCHEME|INVALID/.test(s) ? 'bad' : 'neutral');

/** Farmers' contributions, one line per deposit slip; open a deposit to see and move its contributions. */
export function Contributions({ id }: { id: number }) {
  const deposits = useDeposits(id);
  const [open, setOpen] = useState<string>();
  const items = useContributions(id, open);
  const call = useCall();
  const move = (move: 'confirm' | 'eft', target: { reference?: string; contributionId?: number }) =>
    call.mutate({ method: 'put', path: `/schemes/${id}/contributions/status`, body: { move, ...target } });

  const depositColumns = useMemo(() => [
    depositCol.accessor((d) => (d.reference === '0' ? 'No deposit yet' : d.reference), { id: 'ref', header: 'Deposit reference', meta: { width: '22%', mono: true },
      cell: (c) => <Anchor component="button" fw={600} c="dark.8" onClick={() => setOpen(c.row.original.reference)}>{c.getValue()}</Anchor> }),
    depositCol.accessor((d) => d.location ?? '–', { id: 'location', header: 'Collection point', meta: { width: '22%' } }),
    depositCol.accessor('collected', { header: 'Collected', meta: { width: '12%', nowrap: true }, cell: (c) => formatDate(c.getValue()) }),
    depositCol.accessor('contributions', { header: 'Beneficiaries', meta: { width: '9%', align: 'right' } }),
    depositCol.accessor('amount', { header: 'Amount (K)', meta: { width: '13%', align: 'right', mono: true }, cell: (c) => formatMoney(c.getValue(), false) }),
    depositCol.accessor((d) => Object.keys(d.statuses).join(','), { id: 'status', header: 'Status', meta: { width: '22%' },
      cell: (c) => <Group gap={4}>{Object.entries(c.row.original.statuses).map(([s, n]) => <StatusChip key={s} label={`${humanize(s)}${Object.keys(c.row.original.statuses).length > 1 ? ` (${n})` : ''}`} tone={statusTone(s)} />)}</Group> }),
  ], []);
  const contributionColumns = useMemo(() => [
    contributionCol.accessor((x) => x.farmer ?? '', { id: 'farmer', header: 'Beneficiary', meta: { width: '24%' }, cell: (c) => <FarmerName id={c.row.original.farmerId} name={c.getValue()} /> }),
    contributionCol.accessor((x) => x.nrc ?? '–', { id: 'nrc', header: 'NRC', meta: { width: '13%', mono: true } }),
    contributionCol.accessor('amount', { header: 'Amount (K)', meta: { width: '11%', align: 'right', mono: true }, cell: (c) => formatMoney(c.getValue(), false) }),
    contributionCol.accessor('collected', { header: 'Collected', meta: { width: '11%', nowrap: true }, cell: (c) => formatDate(c.getValue()) }),
    contributionCol.accessor((x) => x.recordedBy ?? '–', { id: 'by', header: 'Recorded by', meta: { width: '14%' } }),
    contributionCol.accessor('status', { header: 'Status', meta: { width: '15%' }, cell: (c) => <StatusChip label={humanize(c.getValue())} tone={statusTone(c.getValue())} /> }),
    contributionCol.display({ id: 'act', header: '', meta: { width: '12%', align: 'right' }, cell: (c) => (
      c.row.original.status === 'DEPOSIT_CONFIRMED'
        ? <Button size="compact-xs" variant="light" color="navy.8" loading={call.isPending} onClick={() => move('eft', { contributionId: c.row.original.id })}>Request EFT</Button>
        : /PENDING|REGISTERED/.test(c.row.original.status)
          ? <Button size="compact-xs" variant="light" color="navy.8" loading={call.isPending} onClick={() => move('confirm', { contributionId: c.row.original.id })}>Confirm</Button>
          : null) }),
  ], [call.isPending]); // eslint-disable-line react-hooks/exhaustive-deps

  const total = (deposits.data ?? []).reduce((n, d) => n + Number(d.amount), 0);
  const current = deposits.data?.find((d) => d.reference === open);
  return (
    <>
      {call.isError && <Alert color="red" variant="light" mb="xs">{(call.error as Error).message}</Alert>}
      {open === undefined ? (
        <DataTable label="Deposits" data={deposits.data ?? []} columns={depositColumns} getRowId={(d) => d.reference} loading={deposits.isLoading}
                   footer={deposits.isError ? `Could not load: ${(deposits.error as Error).message}` : `${deposits.data?.length ?? 0} deposits · ${formatMoney(total)}`}
                   emptyMessage="No beneficiary contributions have been collected on this scheme." />
      ) : (
        <>
          <Group justify="space-between" mb="xs">
            <Group gap="xs"><Button size="compact-sm" variant="subtle" onClick={() => setOpen(undefined)}>‹ All deposits</Button>
              <Text fw={600}>{open === '0' ? 'Contributions not yet on a deposit' : `Deposit ${open}`}</Text>
              {current && <Text c="dimmed" fz={13}>{current.location} · {current.contributions} beneficiaries · {formatMoney(current.amount)}</Text>}</Group>
            <Group gap="xs">
              <Button size="compact-sm" variant="default" loading={call.isPending}
                      onClick={() => { if (window.confirm('Mark every contribution on this deposit as deposit confirmed?')) move('confirm', { reference: open }); }}>Confirm whole deposit</Button>
              <Button size="compact-sm" color="navy.8" loading={call.isPending}
                      onClick={() => { if (window.confirm('Request the EFT transfer for every contribution on this deposit?')) move('eft', { reference: open }); }}>Request EFT for deposit</Button>
            </Group>
          </Group>
          <DataTable label="Contributions" data={items.data ?? []} columns={contributionColumns} getRowId={(x) => String(x.id)} loading={items.isLoading}
                     footer={items.isError ? `Could not load: ${(items.error as Error).message}` : `${items.data?.length ?? 0} contributions`} />
        </>
      )}
    </>
  );
}

// ---------- biometrics: farmers holding a biometric card ----------

const cardCol = createColumnHelper<CardHolder>();

export function Biometrics({ id }: { id: number }) {
  const [typed, setTyped] = useState('');
  const [search] = useDebouncedValue(typed, 350);
  const [page, setPage] = useState(0);
  const q = useCardHolders(id, search, page * 100);
  const columns = useMemo(() => [
    cardCol.accessor((c) => c.farmer ?? '', { id: 'farmer', header: 'Beneficiary', meta: { width: '26%' }, cell: (c) => <FarmerName id={c.row.original.farmerId} name={c.getValue()} /> }),
    cardCol.accessor((c) => c.nrc ?? '–', { id: 'nrc', header: 'NRC', meta: { width: '14%', mono: true } }),
    cardCol.accessor((c) => c.cardNumber ?? '–', { id: 'card', header: 'Card number', meta: { width: '18%', mono: true } }),
    cardCol.accessor((c) => humanize(c.storage), { id: 'storage', header: 'Storage', meta: { width: '12%' } }),
    cardCol.accessor((c) => c.town ?? '–', { id: 'town', header: 'Town', meta: { width: '14%' } }),
    cardCol.accessor('issued', { header: 'Card issued', meta: { width: '14%', nowrap: true }, cell: (c) => formatDate(c.getValue()) }),
  ], []);
  return (
    <>
      <FilterBar><Search value={typed} onChange={(v) => { setTyped(v); setPage(0); }} placeholder="Beneficiary, NRC or card number" /></FilterBar>
      <DataTable label="Biometric cards" data={q.data?.rows ?? []} columns={columns} getRowId={(c) => String(c.cardId)} loading={q.isLoading}
                 footer={q.isError ? `Could not load: ${(q.error as Error).message}` : 'Beneficiaries on this scheme verified at a POS (fingerprints and biometric card)'}
                 footerRight={<Pager total={q.data?.total ?? 0} page={page} setPage={setPage} />}
                 emptyMessage="No beneficiary on this scheme holds a biometric card yet." />
    </>
  );
}

// ---------- credit ----------

const runCol = createColumnHelper<CreditRun>();
const creditCol = createColumnHelper<CardCredit>();

export function Credit({ id }: { id: number }) {
  const [run, setRun] = useState<number>();
  const [page, setPage] = useState(0);
  const q = useCredit(id, run);
  const call = useCall();
  const runColumns = useMemo(() => [
    runCol.accessor((r) => r.reference && r.reference !== 'NONE' ? r.reference : `Run ${r.id}`, { id: 'ref', header: 'Credit run', meta: { width: '20%', mono: true },
      cell: (c) => <Anchor component="button" fw={600} c="dark.8" onClick={() => { setRun(c.row.original.id); setPage(0); }}>{c.getValue()}</Anchor> }),
    runCol.accessor('amount', { header: 'Per beneficiary (K)', meta: { width: '14%', align: 'right', mono: true }, cell: (c) => formatMoney(c.getValue(), false) }),
    runCol.accessor('cards', { header: 'Cards credited', meta: { width: '13%', align: 'right' } }),
    runCol.accessor('issued', { header: 'Total (K)', meta: { width: '14%', align: 'right', mono: true }, cell: (c) => formatMoney(c.getValue(), false) }),
    runCol.accessor((r) => humanize(r.status), { id: 'status', header: 'Status', meta: { width: '15%' } }),
    runCol.accessor('created', { header: 'Created', meta: { width: '12%', nowrap: true }, cell: (c) => formatDate(c.getValue()) }),
    runCol.display({ id: 'act', header: '', meta: { width: '12%', align: 'right' }, cell: (c) => (
      <Button size="compact-xs" variant="light" color="navy.8" loading={call.isPending}
              onClick={() => { if (window.confirm(`Credit ${formatMoney(c.row.original.amount)} to every beneficiary on this scheme who has not had this run yet?`)) call.mutate({ method: 'post', path: `/schemes/${id}/credit/runs/${c.row.original.id}/issue` }); }}>
        Issue to cards
      </Button>) }),
  ], [id, call]);
  const creditColumns = useMemo(() => [
    creditCol.accessor((x) => x.farmer ?? '', { id: 'farmer', header: 'Beneficiary', meta: { width: '22%' }, cell: (c) => <FarmerName id={c.row.original.farmerId} name={c.getValue()} /> }),
    creditCol.accessor((x) => x.nrc ?? '–', { id: 'nrc', header: 'NRC', meta: { width: '12%', mono: true } }),
    creditCol.accessor('amount', { header: 'Amount (K)', meta: { width: '11%', align: 'right', mono: true }, cell: (c) => formatMoney(c.getValue(), false) }),
    creditCol.accessor((x) => (x.runId ? `Run ${x.runId}` : 'Single credit'), { id: 'source', header: 'From', meta: { width: '11%' } }),
    creditCol.accessor('created', { header: 'Credited', meta: { width: '11%', nowrap: true }, cell: (c) => formatDate(c.getValue()) }),
    creditCol.accessor((x) => (x.disbursed ? `Collected onto card ${formatDate(x.disbursedOn)}${x.disbursedAt ? ` at ${x.disbursedAt}` : ''}` : x.active ? 'Available' : 'On hold'), {
      id: 'state', header: 'Status', meta: { width: '21%' },
      cell: (c) => <StatusChip label={c.getValue()} tone={c.row.original.disbursed ? 'neutral' : c.row.original.active ? 'good' : 'bad'} /> }),
    creditCol.display({ id: 'act', header: '', meta: { width: '12%', align: 'right' }, cell: (c) => (
      c.row.original.disbursed ? null :
        <Button size="compact-xs" variant="subtle" color={c.row.original.active ? 'red' : 'green'} loading={call.isPending}
                onClick={() => call.mutate({ method: 'put', path: `/schemes/${id}/credit/cards/${c.row.original.id}`, body: { active: !c.row.original.active } })}>
          {c.row.original.active ? 'Put on hold' : 'Release'}
        </Button>) }),
  ], [id, call]);
  return (
    <>
      {call.isError && <Alert color="red" variant="light" mb="xs">{(call.error as Error).message}</Alert>}
      {call.isSuccess && <Alert color="green" variant="light" mb="xs" withCloseButton onClose={() => call.reset()}>Done. Credit runs are issued in the background; the list fills over a few minutes.</Alert>}
      {(q.data?.runs.length ?? 0) > 0 && (
        <DataTable label="Credit runs" data={q.data?.runs ?? []} columns={runColumns} getRowId={(r) => String(r.id)} loading={q.isLoading}
                   footer={`${q.data?.runs.length} credit runs`} />
      )}
      <Group justify="space-between" mt="md" mb="xs">
        <Text fw={600}>{run ? `Card credits from run ${run}` : 'Card credits'}</Text>
        <Group gap="xs">
          {run && <Button size="compact-sm" variant="subtle" onClick={() => { setRun(undefined); setPage(0); }}>Show all</Button>}
          <FormDialog mode="create" title="Credit a beneficiary's card" path={`/schemes/${id}/credit/cards`} submitLabel="Credit card"
                      fields={[{ name: 'nrc', label: 'Beneficiary NRC', required: true, placeholder: '123456/12/1', description: 'The beneficiary must be on this scheme and hold a biometric card' },
                               { name: 'amount', label: 'Amount', kind: 'money', required: true }]}
                      trigger={(open) => <Button size="compact-sm" color="navy.8" onClick={open}>Credit a card</Button>} />
        </Group>
      </Group>
      <DataTable label="Card credits" data={q.data?.credits ?? []} columns={creditColumns} getRowId={(x) => String(x.id)} loading={q.isLoading}
                 isActive={(x) => x.active}
                 footer={q.isError ? `Could not load: ${(q.error as Error).message}` : `${formatMoney(q.data?.value)} in ${q.data?.total.toLocaleString('en-GB') ?? 0} credits`}
                 footerRight={<Pager total={q.data?.total ?? 0} page={page} setPage={setPage} />}
                 emptyMessage="No card credits on this scheme." />
    </>
  );
}

// ---------- dashboard ----------

/** " · 12 months to Dec 2018" when the latest activity is before this month. */
function monthsTo(last?: string) {
  if (!last) return '';
  const now = new Date();
  const y = Number(last.slice(0, 4)), m = Number(last.slice(5, 7));
  if (y === now.getFullYear() && m === now.getMonth() + 1) return '';
  return ` · 12 months to ${new Date(y, m - 1, 1).toLocaleDateString('en-GB', { month: 'short', year: 'numeric' })}`;
}

const SALE_KIND: Record<string, string> = { CASH: 'Cash', E_MONEY: 'Card (e-money)', SCHEME: 'Scheme', CREDIT: 'Credit', CONTRACT: 'Contract', UNKNOWN: 'Unknown' };
const grid = (min: number) => ({ display: 'grid', gridTemplateColumns: `repeat(auto-fit, minmax(${min}px, 1fr))`, gap: 12 }) as const;

/** The scheme's trading: sales, produce bought and card credit, as charts (shared by the scheme home and the Dashboard tab). */
export function SchemeCommerceCharts({ id }: { id: number }) {
  const q = useSchemeCommerce(id);
  const d = q.data;
  const wait = q.isLoading ? 'Loading…' : undefined;
  if (q.isError) return <Text c="dimmed">Could not load the scheme's trading: {(q.error as Error).message}</Text>;
  return (
    <div style={grid(280)}>
      <ChartPanel title={`Sales by month (value)${monthsTo(d?.lastSale)}`}>
        <MonthBars months={12} end={d?.lastSale} format={formatMoneyShort} empty="No sales on the scheme in this period."
                   points={d?.salesByMonth.map((m) => ({ month: m.key ?? '', value: m.value }))} />
      </ChartPanel>
      <ChartPanel title="Top products sold (value)">
        <BarList bars={d?.topProducts.map((k) => ({ label: `${k.label ?? 'Product'} · ${Number(k.quantity ?? 0).toLocaleString('en-GB')}`, count: k.value }))}
                 max={10} format={formatMoneyShort} empty={wait ?? 'No items recorded on the scheme sales.'} />
      </ChartPanel>
      <ChartPanel title="Sales by location (value)">
        <BarList bars={d?.salesByLocation.map((k) => ({ label: `${k.label ?? 'Location'} · ${k.count.toLocaleString('en-GB')}`, count: k.value }))}
                 max={10} format={formatMoneyShort} empty={wait ?? 'No sales on the scheme.'} />
      </ChartPanel>
      <ChartPanel title={`Produce bought by month (value)${monthsTo(d?.lastPurchase)}`}>
        <MonthBars months={12} end={d?.lastPurchase} format={formatMoneyShort} empty="No produce bought in this period."
                   points={d?.purchasesByMonth.map((m) => ({ month: m.key ?? '', value: m.value }))} />
      </ChartPanel>
      <ChartPanel title="Produce bought by commodity (value)">
        <BarList bars={d?.purchasesByCommodity.map((k) => ({ label: `${k.label ?? 'Commodity'} · ${Number(k.quantity ?? 0).toLocaleString('en-GB')}${k.uom ? ` ${k.uom.toLowerCase()}` : ''}`, count: k.value }))}
                 max={8} format={formatMoneyShort} empty={wait ?? 'No produce bought on the scheme.'} />
      </ChartPanel>
      <ChartPanel title="Produce bought by location (value)">
        <BarList bars={d?.purchasesByLocation.map((k) => ({ label: `${k.label ?? 'Location'} · ${k.count.toLocaleString('en-GB')}`, count: k.value }))}
                 max={8} format={formatMoneyShort} empty={wait ?? 'No produce bought on the scheme.'} />
      </ChartPanel>
      <ChartPanel title="Card credit issued by month (value)">
        <MonthBars months={12} format={formatMoneyShort} empty="No card credit issued in the last 12 months."
                   points={d?.creditByMonth.map((m) => ({ month: m.key ?? '', value: m.value }))} />
      </ChartPanel>
      <ChartPanel title="Sales by kind (value)">
        <BarList bars={d?.salesByKind.map((k) => ({ label: `${SALE_KIND[k.key ?? ''] ?? humanize(k.key ?? '')} · ${k.count.toLocaleString('en-GB')}`, count: k.value }))}
                 max={6} format={formatMoneyShort} empty={wait ?? 'No sales on the scheme.'} />
      </ChartPanel>
    </div>
  );
}

/** Scheme › Dashboard: figures, the scheme's trading, then its beneficiaries. */
export function SchemeDashboardTab({ id }: { id: number }) {
  const q = useSchemeDashboard(id);
  const c = useSchemeCommerce(id);
  const d = q.data;
  const m = c.data;
  if (q.isError) return <Text c="dimmed">Could not load: {(q.error as Error).message}</Text>;
  const pct = (a: number, b: number) => (b > 0 ? `${Math.round((a / b) * 100)}%` : '–');
  return (
    <div style={{ flex: '1 1 auto', minHeight: 0, overflowY: 'auto', display: 'flex', flexDirection: 'column', gap: 12 }}>
      <div style={grid(150)}>
        <FigureTile label="Beneficiaries" value={d ? d.farmers.toLocaleString('en-GB') : '…'} note={d ? `${d.withCards.toLocaleString('en-GB')} holding a card` : undefined} />
        <FigureTile label="Verified at a POS" value={d ? d.verifiedFarmers.toLocaleString('en-GB') : '…'} note={d ? `${pct(d.verifiedFarmers, d.farmers)} of beneficiaries` : undefined} />
        <FigureTile label="Sold on the scheme" value={m ? formatMoneyShort(m.sold) : '…'} note={m ? `${m.sales.toLocaleString('en-GB')} sales · ${m.beneficiaries.toLocaleString('en-GB')} served` : undefined} mono />
        <FigureTile label="Average sale" value={m ? formatMoneyShort(m.averageSale) : '…'} note={m ? (m.lastSale ? `last ${formatDate(m.lastSale)}` : 'no sales yet') : undefined} mono />
        <FigureTile label="Produce bought" value={m ? formatMoneyShort(m.bought) : '…'} note={m ? `${m.purchases.toLocaleString('en-GB')} purchases · ${m.suppliers.toLocaleString('en-GB')} suppliers` : undefined} mono />
        <FigureTile label="Card credit" value={m ? formatMoneyShort(m.creditIssued) : '…'} note={m ? `${formatMoneyShort(m.creditCollected)} collected onto cards` : undefined} mono />
        <FigureTile label="Inputs collected" value={d ? (d.allocated > 0 ? pct(d.collected, d.allocated) : '–') : '…'} note="of the allocation" />
      </div>
      <SchemeCommerceCharts id={id} />
      <div style={grid(280)}>
        <ChartPanel title="Beneficiaries by district">
          <BarList bars={(d?.farmersByDistrict ?? []).map((x) => ({ label: x.label, count: x.count }))} max={10} otherNoun="districts" empty={q.isLoading ? 'Loading…' : 'No beneficiaries enrolled.'} />
        </ChartPanel>
        <ChartPanel title="Enrolments by year">
          <BarList bars={(d?.enrolmentsByYear ?? []).map((x) => ({ label: x.label, count: x.count }))} max={12} empty={q.isLoading ? 'Loading…' : 'No enrolments.'} />
        </ChartPanel>
        <ChartPanel title="Beneficiary contributions by status (K)">
          <BarList bars={(d?.contributionsByStatus ?? []).map((x) => ({ label: `${humanize(x.label)} · ${x.count.toLocaleString('en-GB')}`, count: Number(x.value ?? 0) }))}
                   format={(v) => formatMoneyShort(v)} empty={q.isLoading ? 'Loading…' : 'No contributions.'} />
        </ChartPanel>
      </div>
    </div>
  );
}
