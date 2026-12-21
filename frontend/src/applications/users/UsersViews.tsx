import { ViewSwitch } from '@/components/Page';
import { useBase } from '../common';

/** Dashboard, List and Roles views of the Users application. */
export function UsersViews() {
  const base = useBase();
  return <ViewSwitch label="Users views" views={[{ label: 'Dashboard', to: base }, { label: 'List', to: `${base}/list` }, { label: 'Roles', to: `${base}/roles` }]} />;
}
