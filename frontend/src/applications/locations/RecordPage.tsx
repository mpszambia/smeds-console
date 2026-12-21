import { Anchor, Button, Group, NumberInput, Text, TextInput } from '@mantine/core';
import { useDebouncedValue } from '@mantine/hooks';
import { IconCurrentLocation, IconMapPin, IconSearch } from '@tabler/icons-react';
import { createColumnHelper } from '@tanstack/react-table';
import { useMemo, useState } from 'react';
import { Link, Route, Routes, useParams } from 'react-router-dom';
import { genderLabel } from '@/applications/farmers/shared';
import { typeLabel as orgTypeLabel } from '@/applications/organizations/api';
import { DataTable } from '@/components/DataTable';
import { LazyMap } from '@/components/LazyMap';
import { LegacyEmbed } from '@/components/LegacyEmbed';
import { FormDialog, type Field } from '@/components/FormDialog';
import { FilterBar, Page } from '@/components/Page';
import { DetailList, Figure, RecordHeader, RecordTabs } from '@/components/Record';
import { StatusChip } from '@/components/StatusChip';
import { formatDate, formatMoney, formatMoneyShort, formatQuantity, humanize } from '@/lib/format';
import { useAppPath } from '@/shell/appLinks';
import {
  typeLabel, useFarmers, useLocation, useProducts, usePurchases, useSales, useSetPosition, useUsers,
  type Farmer, type LocationRecord, type Person, type Product, type Purchase, type Sale,
} from './api';
import { useBase } from './shared';

const LEGACY = '/restricted/admin/locations';

/** One location: header with figures, then its views. */
export function RecordPage() {
  const base = useBase();
  const { module } = useParams();
  const id = Number(useParams().id);
  const r = useLocation(Number.isFinite(id) ? id : undefined);
  const d = r.data;
  const orgs = useAppPath('organizations', module);

  if (r.isError) {
    return <Page><Text c="dimmed">{(r.error as Error).message}. <Anchor component={Link} to={`${base}/list`}>Back to the list</Anchor></Text></Page>;
  }
  const legacy = (url: string, title: string) => <LegacyEmbed url={`${LEGACY}/${url}`} title={`${title} (legacy page)`} />;

  return (
    <Page>
      <RecordHeader
        backTo={`${base}/list`} backLabel="Locations"
        title={d?.name ?? 'Loading…'}
        status={d && (d.active ? <StatusChip label="Active" tone="good" /> : <StatusChip label="Inactive" tone="neutral" />)}
        actions={d && <FormDialog mode="edit" title={`Edit ${d.name}`} path={`/locations/${id}`} fields={LOCATION_FIELDS}
                                  initial={{ locationName: d.name, locationCode: d.code ?? '', locationPhone: d.phone ?? '', street: d.street ?? '',
                                             capacity: d.capacity, minLevel: d.minLevel, maxLevel: d.maxLevel, active: d.active }} />}
        facts={d && (
          <>
            {typeLabel(d.type)}
            {d.organization ? <> · {orgs && d.organizationId
              ? <Anchor component={Link} to={`${orgs}/${d.organizationId}`} fz="inherit" c="dimmed" underline="always">{d.organization}</Anchor>
              : d.organization}</> : ''}
            {d.town || d.district ? ` · ${[d.town, d.district].filter(Boolean).join(', ')}` : ''}
          </>
        )}
        figures={<>
          <Figure label="Retail sales" value={d ? formatMoneyShort(d.figures.salesValue) : '…'} mono />
          <Figure label="Produce bought" value={d ? formatMoneyShort(d.figures.purchasesValue) : '…'} mono />
          <Figure label="Last activity" value={d ? formatDate([d.figures.lastSale, d.figures.lastPurchase].filter(Boolean).sort().at(-1)) : '…'} />
          <Figure label="Farmers registered" value={d ? d.figures.farmersRegistered.toLocaleString('en-GB') : '…'} />
          <Figure label="Users" value={d ? String(d.figures.users) : '…'} />
        </>}
      />
      <RecordTabs base={`${base}/${id}`}
        tabs={[
          { path: '', label: 'Details' },
          { path: 'products', label: 'Products' },
          { path: 'sales', label: 'Sales' },
          { path: 'purchases', label: 'Produce bought' },
          { path: 'farmers', label: 'Farmers' },
          { path: 'users', label: 'Users' },
        ]}
        more={[
          { path: 'float', label: 'Float account' },
          { path: 'day-end', label: 'Day-end reports' },
          { path: 'receipt-books', label: 'Receipt books' },
        ]} />
      <Routes>
        <Route index element={d ? <Details d={d} orgs={orgs} /> : null} />
        <Route path="products" element={<Products id={id} />} />
        <Route path="sales" element={<Sales id={id} />} />
        <Route path="purchases" element={<Purchases id={id} />} />
        <Route path="farmers" element={<Farmers id={id} />} />
        <Route path="users" element={<Users id={id} />} />
        <Route path="float" element={d ? legacy(`ViewLocationVault.jsp?id=${id}&loc=${encodeURIComponent(d.name)}`, 'Float account') : null} />
        <Route path="day-end" element={legacy(`DayEndReports.jsp?id=${id}`, 'Day-end reports')} />
        <Route path="receipt-books" element={legacy(`viewAssignedReceiptBooks.jsp?locationId=${id}`, 'Receipt books')} />
      </Routes>
    </Page>
  );
}

function Details({ d, orgs }: { d: LocationRecord; orgs?: string }) {
  const has = d.surveyed && d.latitude != null && d.longitude != null;
  const coords = has ? `${d.latitude!.toFixed(5)}, ${d.longitude!.toFixed(5)}`
    : d.latitude != null ? 'Not recorded (the form\'s default point)' : 'Not recorded';
  const [editing, setEditing] = useState(false);
  const [picked, setPicked] = useState<{ lat: number; lng: number } | null>(null);
  const [gpsError, setGpsError] = useState<string | null>(null);
  const save = useSetPosition(d.id);
  const approx = !has && d.approxLatitude != null && d.approxLongitude != null;
  const pins = useMemo(() => {
    // While picking, keep the approximate pin as a guide (and the map zoomed on it) until a marker is placed.
    if (editing) return approx && !picked ? [{ id: d.id, lat: d.approxLatitude!, lng: d.approxLongitude!, title: `${d.district ?? 'District'} (approximate)`, approximate: true }] : [];
    if (has) return [{ id: d.id, lat: d.latitude!, lng: d.longitude!, title: d.name }];
    if (approx) return [{ id: d.id, lat: d.approxLatitude!, lng: d.approxLongitude!, title: `${d.name}, ${d.district ?? 'district'}`, approximate: true }];
    return [];
  }, [has, approx, d, editing, picked]);
  const picking = useMemo(() => (editing ? { picked, onPick: (lat: number, lng: number) => setPicked({ lat, lng }) } : undefined), [editing, picked]);

  const start = () => {
    setPicked(has ? { lat: d.latitude!, lng: d.longitude! } : null);
    setGpsError(null);
    save.reset();
    setEditing(true);
  };
  const useDeviceGps = () => {
    setGpsError(null);
    navigator.geolocation?.getCurrentPosition(
      (p) => setPicked({ lat: p.coords.latitude, lng: p.coords.longitude }),
      (e) => setGpsError(e.code === 1
        ? 'Location access was refused by this browser. Allow it in the browser\'s site settings, or click the map instead.'
        : 'This device\'s position could not be found. Click the map or type the coordinates instead.'),
      { enableHighAccuracy: true, timeout: 15000 });
  };
  const submit = () => picked && save.mutate({ latitude: picked.lat, longitude: picked.lng }, { onSuccess: () => setEditing(false) });

  return (
    <div style={{ flex: 1, minHeight: 0, display: 'grid', gridTemplateColumns: 'minmax(0, 1.1fr) minmax(0, 1fr)', gap: 12 }}>
      <div style={{ minHeight: 0, overflowY: 'auto' }}>
        <Details2 d={d} orgs={orgs} coords={coords} />
      </div>
      <div style={{ display: 'flex', flexDirection: 'column', gap: 8, minHeight: 0 }}>
        <div style={{ position: 'relative', flex: 1, minHeight: 240, border: `1px solid ${editing ? '#1F5F8B' : '#DDE2E5'}`, borderRadius: 8, overflow: 'hidden' }}>
          <LazyMap pins={pins} singleZoom={approx ? 9 : 14} label={`Map of ${d.name}`} picking={picking} />
          {!has && !editing && (
            <div style={{ position: 'absolute', left: 12, right: 12, top: 12, background: 'rgba(255,255,255,0.94)', border: '1px solid #DDE2E5',
                          borderRadius: 6, padding: '6px 10px', fontSize: 12.5, color: '#5B6770' }}>
              {approx
                ? `Position not recorded: shown approximately in ${d.district ?? 'its district'}. Set the position to place it exactly.`
                : 'This location\'s position has not been recorded, so it can\'t be shown on the map yet.'}
            </div>
          )}
          {editing && (
            <div style={{ position: 'absolute', left: 12, right: 12, top: 12, background: 'rgba(255,255,255,0.96)', border: '1px solid #B5CCDA',
                          borderRadius: 6, padding: '6px 10px', fontSize: 12.5, color: '#24495A' }}>
              Click the map where {d.name} is, or drag the marker. Zoom in for accuracy.
            </div>
          )}
        </div>
        {!editing ? (
          <Group justify="flex-end">
            <Button size="compact-sm" variant="default" leftSection={<IconMapPin size={14} />} onClick={start}>
              {has ? 'Change position' : 'Set position'}
            </Button>
          </Group>
        ) : (
          <Group gap={8} wrap="wrap" align="flex-end">
            <NumberInput size="xs" label="Latitude" w={120} decimalScale={6} min={-90} max={90} hideControls value={picked?.lat ?? ''}
                         onChange={(v) => typeof v === 'number' && setPicked({ lat: v, lng: picked?.lng ?? 28.3 })} />
            <NumberInput size="xs" label="Longitude" w={120} decimalScale={6} min={-180} max={180} hideControls value={picked?.lng ?? ''}
                         onChange={(v) => typeof v === 'number' && setPicked({ lat: picked?.lat ?? -15.4, lng: v })} />
            {'geolocation' in navigator && (
              <Button size="xs" variant="subtle" leftSection={<IconCurrentLocation size={14} />} onClick={useDeviceGps}
                      title="Use this device's GPS (when you are at the location)">My position</Button>
            )}
            <div style={{ flex: 1 }} />
            <Button size="xs" variant="default" onClick={() => setEditing(false)} disabled={save.isPending}>Cancel</Button>
            <Button size="xs" color="navy.8" onClick={submit} disabled={!picked} loading={save.isPending}>Save position</Button>
            {gpsError && <Text fz={12} c="orange.8" w="100%">{gpsError}</Text>}
            {save.isError && <Text fz={12} c="red" w="100%">{(save.error as Error).message}</Text>}
          </Group>
        )}
      </div>
    </div>
  );
}

const has = (coords: string) => /^-?\d/.test(coords);

function Details2({ d, orgs, coords }: { d: LocationRecord; orgs?: string; coords: string }) {
  return (
    <DetailList single items={[
      ['Name', d.name],
      ['Code', d.code, true],
      ['Type', typeLabel(d.type)],
      ['Organisation', d.organization && orgs && d.organizationId
        ? <Anchor component={Link} to={`${orgs}/${d.organizationId}`} fz="inherit">{d.organization}</Anchor> : d.organization],
      ['Organisation type', orgTypeLabel(d.organizationType)],
      ['Phone', d.phone, true],
      ['Street', d.street],
      ['Town', [d.town, d.district, d.province].filter(Boolean).join(', ') || '–'],
      ['Coordinates', coords, has(coords)],
      ['Storage capacity', Number(d.capacity) ? Number(d.capacity).toLocaleString('en-GB') : '–'],
      ['Stock levels (min / max)', Number(d.minLevel) || Number(d.maxLevel) ? `${Number(d.minLevel).toLocaleString('en-GB')} / ${Number(d.maxLevel).toLocaleString('en-GB')}` : '–'],
      ['Schemes', String(d.figures.schemes)],
      ['Added', formatDate(d.created)],
      ['Status', d.active ? 'Active' : 'Inactive'],
    ]} />
  );
}

const productCol = createColumnHelper<Product>();

function Products({ id }: { id: number }) {
  const q = useProducts(id);
  const columns = useMemo(() => [
    productCol.accessor((p) => p.name ?? `Input ${p.inputId}`, { id: 'name', header: 'Input', meta: { width: '34%' }, cell: (c) => <b>{c.getValue()}</b> }),
    productCol.accessor((p) => p.inputType ?? '–', { id: 'type', header: 'Type', meta: { width: '20%' } }),
    productCol.accessor((p) => p.owner ?? '–', { id: 'owner', header: 'Supplier', meta: { width: '28%' } }),
    productCol.accessor('price', { header: 'Price (K)', meta: { width: '18%', align: 'right', mono: true }, cell: (c) => (Number(c.getValue()) ? formatMoney(c.getValue(), false) : '–') }),
  ], []);
  return (
    <DataTable label="Products stocked" data={q.data ?? []} columns={columns} getRowId={(p) => String(p.inputId)} isActive={(p) => p.active} loading={q.isLoading}
               footer={q.isError ? `Could not load: ${(q.error as Error).message}` : `${q.data?.length ?? 0} inputs`}
               emptyMessage="No inputs are set up at this location." />
  );
}

function FarmerCell({ id, name }: { id?: number; name?: string }) {
  const farmers = useAppPath('farmers', useParams().module);
  return id && farmers
    ? <Anchor component={Link} to={`${farmers}/${id}`} fw={600} c="dark.8" underline="hover">{name || `Farmer ${id}`}</Anchor>
    : <>{name || '–'}</>;
}

const saleCol = createColumnHelper<Sale>();

function Sales({ id }: { id: number }) {
  const q = useSales(id);
  const columns = useMemo(() => [
    saleCol.accessor('date', { header: 'Date', meta: { width: '16%', nowrap: true }, cell: (c) => formatDate(c.getValue()) }),
    saleCol.accessor((s) => s.farmer ?? '', { id: 'farmer', header: 'Farmer', meta: { width: '32%' }, cell: (c) => <FarmerCell id={c.row.original.farmerId} name={c.getValue()} /> }),
    saleCol.accessor('items', { header: 'Items', meta: { width: '10%', align: 'right' } }),
    saleCol.accessor('total', { header: 'Total (K)', meta: { width: '18%', align: 'right', mono: true }, cell: (c) => formatMoney(c.getValue(), false) }),
    saleCol.accessor((s) => humanize(s.status), { id: 'status', header: 'Status', meta: { width: '24%', nowrap: true } }),
  ], []);
  const total = (q.data ?? []).reduce((n, s) => n + Number(s.total), 0);
  return (
    <DataTable label="Retail sales" data={q.data ?? []} columns={columns} getRowId={(s) => String(s.id)} loading={q.isLoading}
               footer={q.isError ? `Could not load: ${(q.error as Error).message}` : `${q.data?.length ?? 0} sales · ${formatMoney(total)}${(q.data?.length ?? 0) >= 1000 ? ' · latest 1,000 shown' : ''}`}
               emptyMessage="No retail sales at this location." />
  );
}

const purchaseCol = createColumnHelper<Purchase>();

function Purchases({ id }: { id: number }) {
  const q = usePurchases(id);
  const columns = useMemo(() => [
    purchaseCol.accessor('date', { header: 'Date', meta: { width: '14%', nowrap: true }, cell: (c) => formatDate(c.getValue()) }),
    purchaseCol.accessor((p) => p.commodity ?? '–', { id: 'commodity', header: 'Commodity', meta: { width: '16%' }, cell: (c) => <b>{c.getValue()}</b> }),
    purchaseCol.accessor((p) => p.farmer ?? '', { id: 'farmer', header: 'Farmer', meta: { width: '26%' }, cell: (c) => <FarmerCell id={c.row.original.farmerId} name={c.getValue()} /> }),
    purchaseCol.accessor('quantity', { header: 'Quantity', meta: { width: '14%', align: 'right' }, cell: (c) => formatQuantity(Number(c.getValue()), c.row.original.uom ? humanize(c.row.original.uom) : '') }),
    purchaseCol.accessor('value', { header: 'Value (K)', meta: { width: '14%', align: 'right', mono: true }, cell: (c) => formatMoney(c.getValue(), false) }),
    purchaseCol.accessor((p) => humanize(p.status), { id: 'status', header: 'Status', meta: { width: '16%', nowrap: true } }),
  ], []);
  const total = (q.data ?? []).reduce((n, p) => n + Number(p.value), 0);
  return (
    <DataTable label="Produce bought" data={q.data ?? []} columns={columns} getRowId={(p) => String(p.id)} loading={q.isLoading}
               footer={q.isError ? `Could not load: ${(q.error as Error).message}` : `${q.data?.length ?? 0} deliveries · ${formatMoney(total)}${(q.data?.length ?? 0) >= 1000 ? ' · latest 1,000 shown' : ''}`}
               emptyMessage="No produce has been delivered to this location." />
  );
}

const farmerCol = createColumnHelper<Farmer>();

function Farmers({ id }: { id: number }) {
  const [typed, setTyped] = useState('');
  const [search] = useDebouncedValue(typed, 350);
  const [page, setPage] = useState(0);
  const q = useFarmers(id, search, page * 100);
  const columns = useMemo(() => [
    farmerCol.accessor('name', { header: 'Farmer', meta: { width: '34%' }, cell: (c) => <FarmerCell id={c.row.original.id} name={c.getValue()} /> }),
    farmerCol.accessor((f) => f.nrc ?? '–', { id: 'nrc', header: 'NRC', meta: { width: '22%', mono: true } }),
    farmerCol.accessor((f) => genderLabel(f.gender), { id: 'gender', header: 'Gender', meta: { width: '18%' } }),
    farmerCol.accessor('registered', { header: 'Registered', meta: { width: '26%', nowrap: true }, cell: (c) => formatDate(c.getValue()) }),
  ], []);
  const total = q.data?.total ?? 0;
  const to = Math.min(total, (page + 1) * 100);
  return (
    <>
      <FilterBar>
        <TextInput value={typed} onChange={(e) => { setTyped(e.currentTarget.value); setPage(0); }} placeholder="Name or NRC"
                   leftSection={<IconSearch size={15} />} w={260} aria-label="Search farmers registered here" />
      </FilterBar>
      <DataTable label="Farmers registered here" data={q.data?.rows ?? []} columns={columns} getRowId={(f) => String(f.id)} isActive={(f) => f.active}
                 loading={q.isLoading} emptyMessage={search ? 'No farmers registered here match.' : 'No farmers were registered at this location.'}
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

const userCol = createColumnHelper<Person>();

function Users({ id }: { id: number }) {
  const q = useUsers(id);
  const columns = useMemo(() => [
    userCol.accessor('name', { header: 'Name', meta: { width: '34%' }, cell: (c) => <b>{c.getValue() || '–'}</b> }),
    userCol.accessor((u) => u.userName ?? '–', { id: 'user', header: 'User name', meta: { width: '24%', mono: true } }),
    userCol.accessor((u) => u.role ?? '–', { id: 'role', header: 'Role', meta: { width: '24%' } }),
    userCol.accessor('created', { header: 'Added', meta: { width: '18%', nowrap: true }, cell: (c) => formatDate(c.getValue()) }),
  ], []);
  return (
    <DataTable label="Users at this location" data={q.data ?? []} columns={columns} getRowId={(u) => String(u.id)} isActive={(u) => u.enabled} loading={q.isLoading}
               footer={q.isError ? `Could not load: ${(q.error as Error).message}` : `${q.data?.length ?? 0} users · green: account enabled`}
               emptyMessage="No users work at this location." />
  );
}

const LOCATION_FIELDS: Field[] = [
  { name: 'locationName', label: 'Name', required: true },
  { name: 'locationCode', label: 'Code', required: true },
  { name: 'locationPhone', label: 'Phone' },
  { name: 'street', label: 'Street' },
  { name: 'capacity', label: 'Storage capacity', kind: 'number' },
  { name: 'minLevel', label: 'Minimum stock level', kind: 'number' },
  { name: 'maxLevel', label: 'Maximum stock level', kind: 'number' },
  { name: 'active', label: 'Active', kind: 'switch' },
];
