import { Anchor } from '@mantine/core';
import { Link, useParams } from 'react-router-dom';
import { ViewSwitch } from '@/components/Page';

export function useBase() {
  const { module, app } = useParams();
  return `/${module}/${app}`;
}

export function AppViews() {
  const base = useBase();
  return <ViewSwitch label="Organizations views" views={[{ label: 'Dashboard', to: base }, { label: 'List', to: `${base}/list` }]} />;
}

export function OrgLink({ id, name }: { id: number; name: string }) {
  const base = useBase();
  return <Anchor component={Link} to={`${base}/${id}`} fw={600} c="dark.8" underline="hover">{name}</Anchor>;
}
