import { Paper, Text } from '@mantine/core';
import { createColumnHelper } from '@tanstack/react-table';
import { useMemo } from 'react';
import { Link } from 'react-router-dom';
import { DataTable } from '@/components/DataTable';
import { FigureTile } from '@/components/FigureTile';
import { Page, PageHeader } from '@/components/Page';
import { formatDate, formatMoneyShort } from '@/lib/format';
import { useSummary, type RetailerRow } from './api';
import { AppViews, RetailerLink, useBase } from './shared';

const MONTHS = ['Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun', 'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'];
const col = createColumnHelper<RetailerRow>();

/** SME Retailers › Dashboard: figures and charts link to the list behind them. */
export function DashboardPage() {
  const base = useBase();
  const s = useSummary();
  const d = s.data;

  const columns = useMemo(() => [
    col.accessor('name', { header: 'SME retailer', meta: { width: '34%' }, cell: (c) => <RetailerLink id={c.row.original.id} name={c.getValue()} /> }),
    col.accessor((r) => r.district ?? r.town ?? '–', { id: 'district', header: 'District', meta: { width: '18%' } }),
    col.accessor((r) => r.contact ?? '–', { id: 'contact', header: 'Point of contact', meta: { width: '20%' } }),
    col.accessor('onboarded', { header: 'Onboarded', meta: { width: '14%', nowrap: true }, cell: (c) => formatDate(c.getValue()) }),
  ], []);

  const topDistricts = useMemo(() => {
    const all = d?.byDistrict ?? [];
    const top = all.slice(0, 7);
    const rest = all.slice(7).reduce((n, x) => n + x.count, 0);
    return rest > 0 ? [...top, { label: `Other ${all.length - 7} districts`, count: rest }] : top;
  }, [d]);
  const maxDistrict = Math.max(1, ...topDistricts.map((x) => x.count));
  const maxMonth = Math.max(1, ...(d?.salesByMonth ?? []).map((x) => Number(x.value)));

  return (
    <Page>
      <PageHeader title="SME Retailers" description="Small businesses that sell inputs to beneficiaries and buy their produce" beside={<AppViews />} />
      {s.isError && <Text c="red">Could not load the dashboard: {(s.error as Error).message}</Text>}

      <div style={{ flex: '0 0 auto', display: 'grid', gridTemplateColumns: 'repeat(4, minmax(0, 1fr))', gap: 12 }}>
        <FigureTile label="Registered" value={d ? d.registered.toLocaleString('en-GB') : '…'} note={d ? `${d.onboardedThisYear} onboarded this year` : undefined} to={`${base}/list`} />
        <FigureTile label="Active" value={d ? d.active.toLocaleString('en-GB') : '…'} note={d && d.registered ? `${Math.round((d.active / d.registered) * 100)}% of registered` : undefined} to={`${base}/list?status=active`} />
        <FigureTile label="Inactive" value={d ? d.inactive.toLocaleString('en-GB') : '…'} to={`${base}/list?status=inactive`} />
        <FigureTile label="Sales, last 30 days" value={d ? formatMoneyShort(d.salesLast30Days) : '…'} note="through SME retailers' outlets" mono />
      </div>

      <div style={{ flex: '0 0 auto', display: 'grid', gridTemplateColumns: 'repeat(2, minmax(0, 1fr))', gap: 12 }}>
        <Paper withBorder p="sm" px="md" component="figure" m={0} aria-label="SME retailers by district">
          <Text fw={600} mb={8}>SME retailers by district</Text>
          <div style={{ display: 'flex', flexDirection: 'column', gap: 5 }}>
            {topDistricts.map((x, i) => (
              <Link key={x.label} to={x.label.startsWith('Other') || x.label === 'No district' ? `${base}/list` : `${base}/list?district=${encodeURIComponent(x.label)}`}
                    style={{ display: 'grid', gridTemplateColumns: '150px 1fr 40px', alignItems: 'center', gap: 10, fontSize: 12.5, color: 'inherit', textDecoration: 'none' }}>
                <span style={{ whiteSpace: 'nowrap', overflow: 'hidden', textOverflow: 'ellipsis' }}>{x.label}</span>
                <span style={{ height: 11, borderRadius: 4, width: `${(x.count / maxDistrict) * 100}%`, background: i === 0 ? '#D40924' : '#9FB3BD' }} />
                <span style={{ textAlign: 'right', fontWeight: 600 }}>{x.count}</span>
              </Link>
            ))}
            {d && topDistricts.length === 0 && <Text fz={13} c="dimmed">No districts recorded.</Text>}
          </div>
        </Paper>
        <Paper withBorder p="sm" px="md" component="figure" m={0} aria-label="Sales through SME retailers by month, in kwacha">
          <Text fw={600} mb={8}>Sales by month (K)</Text>
          <div style={{ display: 'flex', gap: 12, alignItems: 'flex-end', height: 132, borderBottom: '1px solid #E3E7EA', paddingBottom: 4 }}>
            {(d?.salesByMonth ?? []).map((m) => (
              <div key={m.month} style={{ flex: 1, display: 'flex', flexDirection: 'column', alignItems: 'center', justifyContent: 'flex-end', gap: 4, height: '100%' }}>
                <span style={{ fontSize: 11.5, fontWeight: 600 }}>{Number(m.value) >= 1000 ? `${Math.round(Number(m.value) / 1000).toLocaleString('en-GB')}k` : Math.round(Number(m.value))}</span>
                <span style={{ width: '60%', height: Math.max(2, (Number(m.value) / maxMonth) * 90), borderRadius: '4px 4px 0 0', background: '#9FB3BD' }} />
                <span style={{ fontSize: 12, color: '#5B6770' }}>{MONTHS.at(Number(m.month.slice(5, 7)) - 1)}</span>
              </div>
            ))}
            {d && d.salesByMonth.length === 0 && <Text fz={13} c="dimmed" style={{ alignSelf: 'center' }}>No sales in the last six months.</Text>}
          </div>
        </Paper>
      </div>

      <DataTable label="Recently onboarded" isActive={(r) => r.active} data={d?.recentlyOnboarded ?? []} columns={columns} getRowId={(r) => String(r.id)}
                 loading={s.isLoading} footer="10 most recently onboarded SME retailers" />
    </Page>
  );
}
