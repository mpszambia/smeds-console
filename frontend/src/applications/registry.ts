import type { ComponentType } from 'react';
import { CommoditiesApp } from './commodities';
import { ContractsApp } from './contracts';
import { FarmersApp } from './farmers';
import { LocationsApp } from './locations';
import { OrganizationsApp } from './organizations';
import { SchemesApp } from './schemes';
import { SmeRetailersApp } from './sme-retailers';

/**
 * Applications already ported to React, keyed by "<application slug>" (all modules) or
 * "<module code>/<application slug>" (one module only). Anything not listed opens its legacy page.
 */
export const reactApplications: Record<string, ComponentType> = {
  'sme-retailers': SmeRetailersApp,
  farmers: FarmersApp,
  schemes: SchemesApp,
  contracts: ContractsApp,
  organizations: OrganizationsApp,
  locations: LocationsApp,
  commodities: CommoditiesApp,
};

export function reactApplicationFor(moduleCode: string, appSlug: string): ComponentType | undefined {
  return reactApplications[`${moduleCode}/${appSlug}`] ?? reactApplications[appSlug];
}
