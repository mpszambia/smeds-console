import type { ComponentType } from 'react';
import { CommoditiesApp } from './commodities';
import { ContractsApp } from './contracts';
import { FarmersApp } from './farmers';
import { InputsApp } from './inputs';
import { LocationsApp } from './locations';
import { OffTakersApp, OrganizationsApp, SuppliersApp } from './organizations';
import { SchemesApp } from './schemes';
import { ServicesApp } from './services';
import { AssetsApp } from './assets';
import { TerminalsApp } from './terminals';
import { MobilesApp } from './mobiles';
import { UsersApp } from './users';
import { FinanceApp } from './finance';
import { StocksApp } from './stocks';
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
  inputs: InputsApp,
  services: ServicesApp,
  assets: AssetsApp,
  terminals: TerminalsApp,
  mobiles: MobilesApp,
  users: UsersApp,
  // Administration's Finance only: Financial Services has its own Finance application.
  'admin/finance': FinanceApp,
  'ism/suppliers': SuppliersApp,
  'ctm/off-takers': OffTakersApp,
  stocks: StocksApp,
};

export function reactApplicationFor(moduleCode: string, appSlug: string): ComponentType | undefined {
  return reactApplications[`${moduleCode}/${appSlug}`] ?? reactApplications[appSlug];
}
