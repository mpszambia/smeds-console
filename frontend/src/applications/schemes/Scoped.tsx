import { Anchor, Badge, Group, Paper, SegmentedControl, SimpleGrid, Stack, Text, TextInput, UnstyledButton } from '@mantine/core';
import { IconSearch } from '@tabler/icons-react';
import { useQuery } from '@tanstack/react-query';
import { createColumnHelper } from '@tanstack/react-table';
import { useEffect, useMemo, useState, type ReactNode } from 'react';
import { Link, Navigate, Route, Routes, useParams } from 'react-router-dom';
import { api } from '@/api/client';
import { useMenu } from '@/api/menu';
import { useSession } from '@/api/session';
import { DataTable } from '@/components/DataTable';
import { FigureTile } from '@/components/FigureTile';
import { FilterBar, Page, PageHeader } from '@/components/Page';
import { DetailList } from '@/components/Record';
import { StatusChip } from '@/components/StatusChip';
import { formatDate, formatMoney, formatMoneyShort } from '@/lib/format';
import { findModule, slugOf } from '@/shell/menuModel';
import { useAppPath } from '@/shell/appLinks';
import { forgetScheme, useSchemeScope, withScheme } from '@/shell/schemeScope';
import { reactApplicationFor } from '../registry';
import { FarmersApp } from '../farmers';
import { ContractsApp } from '../contracts';
import { SmeRetailersApp } from '../sme-retailers';
import homeClasses from '../home/Home.module.css';
import { KIND_LABELS, useScheme, useSchemeDashboard, useSchemeList, type SchemeRecord, type SchemeRow } from './api';
import { Contributions, Credit, SchemeCommerceCharts, SchemeDashboardTab } from './OpsTabs';
import { Commodities, Farmers, Inputs, Participants } from './RecordPage';
import { ActiveChip, KindChips } from './shared';

/*
 * Scheme Operations (Dec 2026): every application in the module speaks to one scheme. Home lists the schemes; picking one
 * opens its home (key figures, then a tile per area), and the side menu's Beneficiaries, Inputs, SME Retailers,
 * Commodities, Contracts, Financials and Transactions then show that scheme only. Which schemes a user may see follows the
 * schemes' own visibility rules (an administrator sees all); per-role scheme access comes with the security work.
 */

// ---------- Home ----------

/** Scheme Operations › Home: the schemes, or the chosen scheme's home. */
export function SchemeOpsHome() {
  const scope = useSchemeScope();
  return scope.inUrl && scope.schemeId ? <SchemeHome id={scope.schemeId} /> : <SchemeChooser />;
}

function SchemeChooser() {
  const { module } = useParams();
  const session = useSession();
  const [typed, setTyped] = useState('');
  const [status, setStatus] = useState('active');
  const list = useSchemeList({ search: typed.trim() || undefined, status: status === 'all' ? undefined : status, offset: 0, limit: 500 });
  useEffect(() => {
    if (module) forgetScheme(module);
  }, [module]);
  const first = session.data?.fullName?.split(' ')[0];
  const rows = list.data?.rows ?? [];
  return (
    <Page>
      <PageHeader title={first ? `Welcome, ${first}` : 'Schemes'}
                  description="Pick a scheme to work on. Beneficiaries, inputs, retailers, commodities, contracts, financials and transactions then show that scheme only." />
      <FilterBar>
        <TextInput value={typed} onChange={(e) => setTyped(e.currentTarget.value)} placeholder="Scheme name or code" leftSection={<IconSearch size={15} />}
                   w={260} aria-label="Search the schemes" />
        <SegmentedControl size="xs" value={status} onChange={setStatus} aria-label="Which schemes"
                          data={[{ value: 'active', label: 'Active' }, { value: 'inactive', label: 'Inactive' }, { value: 'all', label: 'All' }]} />
        <Text fz={12.5} c="dimmed" ml="auto">{list.isLoading ? 'Loading…' : `${(list.data?.total ?? 0).toLocaleString('en-GB')} schemes`}</Text>
      </FilterBar>
      {list.isError && <Text c="red">Could not load the schemes: {(list.error as Error).message}</Text>}
      <SimpleGrid cols={{ base: 1, sm: 2, md: 3, xl: 4 }} spacing={12} verticalSpacing={12} style={{ flex: '0 0 auto' }}>
        {rows.map((s) => <SchemeCard key={s.id} s={s} to={withScheme(`/${module}/home`, s.id)} />)}
      </SimpleGrid>
      {!list.isLoading && rows.length === 0 && <Text c="dimmed" fz={13}>No schemes match.</Text>}
    </Page>
  );
}

function SchemeCard({ s, to }: { s: SchemeRow; to: string }) {
  return (
    <UnstyledButton component={Link} to={to} className={homeClasses.tileLink} aria-label={`Open ${s.name}`}>
      <Paper withBorder p="sm" radius="md" h="100%" className={homeClasses.tile}>
        <Group justify="space-between" wrap="nowrap" gap={6}>
          <Text fw={700} fz={15} className={homeClasses.title} lineClamp={1}>{s.name}</Text>
          {!s.active && <Badge size="xs" variant="light" color="gray">Inactive</Badge>}
        </Group>
        <Text fz={12} className={homeClasses.desc} lineClamp={1}>{[s.code, s.owner].filter(Boolean).join(' · ') || '–'}</Text>
        <Group gap="lg" mt={8}>
          <Text fz={12.5} className={homeClasses.desc}><b className={homeClasses.title}>{s.farmers.toLocaleString('en-GB')}</b> beneficiaries</Text>
          {s.capital > 0 && <Text fz={12.5} className={homeClasses.desc}><b className={homeClasses.title}>{formatMoneyShort(s.capital)}</b> capital</Text>}
        </Group>
        <div style={{ marginTop: 8 }}><KindChips kinds={s.kinds} /></div>
      </Paper>
    </UnstyledButton>
  );
}

function SchemeHome({ id }: { id: number }) {
  const { module: code } = useParams();
  const menu = useMenu();
  const module = findModule(menu.data, code);
  const r = useScheme(id);
  const dash = useSchemeDashboard(id);
  const acc = useSchemeAccount(id);
  const d = r.data;
  const t = dash.data;
  const a = acc.data;
  const apps = module ? module.applications.filter((x) => slugOf(x.name) !== 'home') : [];
  const to = (slug: string) => withScheme(`/${code}/${slug}`, id);
  if (r.isError) return <Page><Text c="dimmed">{(r.error as Error).message}. <Anchor component={Link} to={`/${code}/home`}>All schemes</Anchor></Text></Page>;
  return (
    <Page>
      <PageHeader title={d?.name ?? 'Loading…'}
                  description={d ? `${d.code ? `${d.code} · ` : ''}Owner: ${d.owner ?? '–'} · since ${formatDate(d.created)}` : undefined}
                  beside={d && <ActiveChip active={d.active} />} />
      {d && (
        <Text fz={13.5} c="dark.6" style={{ flex: '0 0 auto', marginTop: -6 }}>
          <Text span fw={700} c="navy.8">Scheme services: </Text>
          {d.kinds.length ? d.kinds.map((k) => KIND_LABELS[k] ?? k).join(', ') : 'none set'}
        </Text>
      )}
      <div style={{ flex: '1 1 auto', minHeight: 0, overflowY: 'auto', display: 'flex', flexDirection: 'column', gap: 12 }}>
      <div style={{ flex: '0 0 auto', display: 'grid', gridTemplateColumns: 'repeat(auto-fit, minmax(140px, 1fr))', gap: 12 }}>
        <FigureTile label="Beneficiaries" value={d ? d.figures.farmers.toLocaleString('en-GB') : '…'} note={t ? `${t.withCards.toLocaleString('en-GB')} holding a card` : undefined} to={to('beneficiaries')} />
        <FigureTile label="Locations" value={d ? String(d.figures.locations) : '…'} />
        <FigureTile label="Sales on the scheme" value={a ? formatMoneyShort(a.salesValue) : '…'} note={a ? `${a.sales.toLocaleString('en-GB')} sales` : undefined} to={to('transactions')} mono />
        <FigureTile label="Card credit issued" value={a ? formatMoneyShort(a.creditIssued) : '…'} note={a ? `${formatMoneyShort(a.creditCollected)} collected` : undefined} to={to('financials')} mono />
        <FigureTile label="Contributions" value={a ? formatMoneyShort(a.contributed) : '…'} note={a ? `${a.contributions.toLocaleString('en-GB')} payments` : undefined} to={to('financials')} mono />
        <FigureTile label="Capital" value={d ? formatMoneyShort(d.capital) : '…'} mono />
      </div>
      <SimpleGrid cols={{ base: 1, sm: 2, md: 3, xl: 4 }} spacing={12} verticalSpacing={12} style={{ flex: '0 0 auto' }}>
        {apps.map((x) => {
          const slug = slugOf(x.name);
          const ported = !!module && !!reactApplicationFor(module.code, slug);
          return (
            <UnstyledButton key={x.id} component={Link} to={to(slug)} className={homeClasses.tileLink}>
              <Paper withBorder p="sm" radius="md" h="100%" className={homeClasses.tile}>
                <Text fw={600} fz={14} className={homeClasses.title}>{x.name}{!ported && <Badge ml={8} size="xs" variant="light" color="gray">legacy</Badge>}</Text>
                <Text fz={12.5} mt={4} lineClamp={2} className={homeClasses.desc}>{SCOPED_DESCRIPTIONS[slug] ?? x.description}</Text>
              </Paper>
            </UnstyledButton>
          );
        })}
      </SimpleGrid>
      <Text fw={800} fz={11} tt="uppercase" lts="0.06em" c="navy.8" mt={6}>Trading on this scheme</Text>
      <SchemeCommerceCharts id={id} />
      </div>
    </Page>
  );
}

/** What each area shows inside a scheme (the menu's own descriptions are written for the whole system). */
const SCOPED_DESCRIPTIONS: Record<string, string> = {
  beneficiaries: 'Beneficiaries enrolled on this scheme; enrol or remove them',
  farmers: 'Beneficiaries enrolled on this scheme; enrol or remove them',
  inputs: 'Inputs on this scheme, with their scheme cost and allocation',
  'sme-retailers': 'Retailers at the scheme\u2019s locations and retailers that have sold on it',
  commodities: 'Commodities bought on this scheme, with their prices',
  contracts: 'Contracts taking part in this scheme',
  financials: 'Card credit, contributions and deposits, the scheme account and dashboard',
  transactions: 'Sales made under this scheme',
};

// ---------- frame for the scheme's areas ----------

function Scoped({ title, children }: { title: string; children: (id: number, scheme?: SchemeRecord) => ReactNode }) {
  const scope = useSchemeScope();
  const r = useScheme(scope.schemeId);
  if (!scope.schemeId) return <Navigate to={`/${scope.module}/home`} replace />;
  return (
    <Page>
      <PageHeader title={title} description={r.data ? `${r.data.name}${r.data.code ? ` · ${r.data.code}` : ''}` : 'Loading…'} />
      {children(scope.schemeId, r.data)}
    </Page>
  );
}

// ---------- the areas ----------

/** Beneficiaries on the scheme; a beneficiary's own record opens as in the Beneficiaries application. */
export function SomBeneficiaries() {
  return (
    <Routes>
      <Route index element={<Scoped title="Beneficiaries">{(id, s) => <Farmers id={id} schemeName={s?.name} />}</Scoped>} />
      <Route path="*" element={<FarmersApp />} />
    </Routes>
  );
}

export function SomInputs() {
  return <Scoped title="Inputs">{(id) => <Inputs id={id} />}</Scoped>;
}

export function SomCommodities() {
  return <Scoped title="Commodities">{(id) => <Commodities id={id} />}</Scoped>;
}

/** Contracts taking part in the scheme; a contract opens as in the Contracts application. */
export function SomContracts() {
  return (
    <Routes>
      <Route index element={<Scoped title="Contracts">{(id) => <Participants id={id} />}</Scoped>} />
      <Route path="*" element={<ContractsApp />} />
    </Routes>
  );
}

/** Retailers connected to the scheme; a retailer opens as in the SME Retailers application. */
export function SomRetailers() {
  return (
    <Routes>
      <Route index element={<Scoped title="SME Retailers">{(id) => <Retailers id={id} />}</Scoped>} />
      <Route path="*" element={<SmeRetailersApp />} />
    </Routes>
  );
}

export function SomFinancials() {
  return <Scoped title="Financials">{(id) => <Financials id={id} />}</Scoped>;
}

// ---------- retailers ----------

interface Retailer {
  id: number; name?: string; type?: string; schemeLocations?: string; atSchemeLocation: boolean; soldOnScheme: boolean;
  sales: number; value: number; lastSale?: string;
}
const retailerCol = createColumnHelper<Retailer>();

function Retailers({ id }: { id: number }) {
  const q = useQuery({ queryKey: ['schemes', id, 'retailers'], queryFn: () => api.get<Retailer[]>(`/schemes/${id}/retailers`) });
  const [show, setShow] = useState('all');
  const [typed, setTyped] = useState('');
  const link = useAppPath('sme-retailers', useParams().module);
  const rows = useMemo(() => (q.data ?? []).filter((r) =>
    (show === 'all' || (show === 'located' ? r.atSchemeLocation : r.soldOnScheme))
    && (!typed.trim() || (r.name ?? '').toLowerCase().includes(typed.trim().toLowerCase()))), [q.data, show, typed]);
  const columns = useMemo(() => [
    retailerCol.accessor((r) => r.name ?? `Organisation ${r.id}`, { id: 'name', header: 'Retailer', meta: { width: '28%' },
      cell: (c) => (link && c.row.original.type === 'AGRO_DEALER'
        ? <Anchor component={Link} to={`${link}/${c.row.original.id}`} fw={600} c="dark.8" underline="hover">{c.getValue()}</Anchor>
        : <b>{c.getValue()}</b>) }),
    retailerCol.accessor((r) => r.schemeLocations ?? '–', { id: 'locs', header: 'Scheme locations', meta: { width: '24%' } }),
    retailerCol.display({ id: 'marks', header: 'On the scheme', meta: { width: '18%' }, cell: (c) => (
      <Group gap={4} wrap="nowrap">
        {c.row.original.atSchemeLocation && <StatusChip label="At a location" tone="neutral" />}
        {c.row.original.soldOnScheme ? <StatusChip label="Has sold" tone="good" /> : <StatusChip label="No sales" tone="pending" />}
      </Group>) }),
    retailerCol.accessor('sales', { header: 'Sales', meta: { width: '8%', align: 'right' }, cell: (c) => c.getValue().toLocaleString('en-GB') }),
    retailerCol.accessor('value', { header: 'Value (K)', meta: { width: '12%', align: 'right', mono: true }, cell: (c) => formatMoney(c.getValue(), false) }),
    retailerCol.accessor('lastSale', { header: 'Last sale', meta: { width: '10%', nowrap: true }, cell: (c) => formatDate(c.getValue()) }),
  ], [link]);
  const all = q.data ?? [];
  return (
    <>
      <FilterBar>
        <TextInput value={typed} onChange={(e) => setTyped(e.currentTarget.value)} placeholder="Retailer name" leftSection={<IconSearch size={15} />}
                   w={240} aria-label="Search the retailers" />
        <SegmentedControl size="xs" value={show} onChange={setShow} aria-label="Which retailers" data={[
          { value: 'all', label: `All (${all.length})` },
          { value: 'located', label: `At scheme locations (${all.filter((r) => r.atSchemeLocation).length})` },
          { value: 'sold', label: `Sold on the scheme (${all.filter((r) => r.soldOnScheme).length})` },
        ]} />
      </FilterBar>
      <DataTable label="Scheme retailers" data={rows} columns={columns} getRowId={(r) => String(r.id)} loading={q.isLoading}
                 footer={q.isError ? `Could not load: ${(q.error as Error).message}` : `${rows.length} retailers`}
                 emptyMessage="No retailers are connected to this scheme yet." />
    </>
  );
}

// ---------- financials ----------

interface Account {
  accountId?: number; capital: number; creditPerBeneficiary: number; cardCredits: number; creditIssued: number; creditCollected: number;
  creditOutstanding: number; contributions: number; contributed: number; sales: number; salesValue: number;
}
const useSchemeAccount = (id: number) =>
  useQuery({ queryKey: ['schemes', id, 'account'], queryFn: () => api.get<Account>(`/schemes/${id}/account`) });

function Financials({ id }: { id: number }) {
  const [view, setView] = useState('account');
  return (
    <Stack gap="sm" style={{ flex: '1 1 auto', minHeight: 0 }}>
      <SegmentedControl size="sm" value={view} onChange={setView} style={{ alignSelf: 'flex-start' }} aria-label="Financials views" data={[
        { value: 'account', label: 'Scheme account' }, { value: 'credit', label: 'Card credits' },
        { value: 'contributions', label: 'Contributions and deposits' }, { value: 'dashboard', label: 'Dashboard' },
      ]} />
      {view === 'account' && <AccountView id={id} />}
      {view === 'credit' && <Credit id={id} />}
      {view === 'contributions' && <Contributions id={id} />}
      {view === 'dashboard' && <SchemeDashboardTab id={id} />}
    </Stack>
  );
}

function AccountView({ id }: { id: number }) {
  const q = useSchemeAccount(id);
  const a = q.data;
  if (q.isError) return <Text c="dimmed">Could not load: {(q.error as Error).message}</Text>;
  return (
    <>
      <div style={{ flex: '0 0 auto', display: 'grid', gridTemplateColumns: 'repeat(auto-fit, minmax(150px, 1fr))', gap: 12 }}>
        <FigureTile label="Capital" value={a ? formatMoneyShort(a.capital) : '…'} mono />
        <FigureTile label="Card credit issued" value={a ? formatMoneyShort(a.creditIssued) : '…'} note={a ? `${a.cardCredits.toLocaleString('en-GB')} credits` : undefined} mono />
        <FigureTile label="Collected onto cards" value={a ? formatMoneyShort(a.creditCollected) : '…'} mono />
        <FigureTile label="Not yet collected" value={a ? formatMoneyShort(a.creditOutstanding) : '…'} mono />
        <FigureTile label="Contributions" value={a ? formatMoneyShort(a.contributed) : '…'} note={a ? `${a.contributions.toLocaleString('en-GB')} payments` : undefined} mono />
        <FigureTile label="Sales on the scheme" value={a ? formatMoneyShort(a.salesValue) : '…'} note={a ? `${a.sales.toLocaleString('en-GB')} sales` : undefined} mono />
      </div>
      <DetailList items={[
        ['Scheme account', a ? (a.accountId ? String(a.accountId) : 'Not set up') : '…', true],
        ['Credit per beneficiary', a ? formatMoney(a.creditPerBeneficiary) : '…', true],
        ['Bank balance', 'Comes with the core-banking link (Fineract); the figures above are what SMEDS has recorded.'],
      ]} />
    </>
  );
}

