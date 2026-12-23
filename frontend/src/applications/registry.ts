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
import { LogisticsApp, StocksApp, SupplyChainApp } from './stocks';
import { TransactionsApp } from './transactions';
import { CreditApp } from './credit';
import { SmeRetailersApp } from './sme-retailers';
import { HomeApp } from './home';
import { CardsApp } from './cards';
import { SomBeneficiaries, SomCommodities, SomContracts, SomFinancials, SomInputs, SomRetailers } from './schemes/Scoped';

/**
 * Applications already ported to React, keyed by "<application slug>" (all modules) or
 * "<module code>/<application slug>" (one module only). Anything not listed opens its legacy page.
 */
export const reactApplications: Record<string, ComponentType> = {
  home: HomeApp,
  cards: CardsApp,
  'sme-retailers': SmeRetailersApp,
  farmers: FarmersApp,
  beneficiaries: FarmersApp,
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
  'ism/supply-chain': SupplyChainApp,
  'ism/transactions': TransactionsApp,
  'ctm/logistics': LogisticsApp,
  'admin/logistics': LogisticsApp,
  // Scheme Operations: each application shows the current scheme only (Dec 2026).
  'som/transactions': TransactionsApp,
  'som/financials': SomFinancials,
  'som/beneficiaries': SomBeneficiaries,
  'som/farmers': SomBeneficiaries,
  'som/inputs': SomInputs,
  'som/commodities': SomCommodities,
  'som/contracts': SomContracts,
  'som/sme-retailers': SomRetailers,
  'fsm/credit': CreditApp,
  'fsm/finance': FinanceApp,
  'lsm/livestock': AssetsApp,
};

export function reactApplicationFor(moduleCode: string, appSlug: string): ComponentType | undefined {
  return reactApplications[`${moduleCode}/${appSlug}`] ?? reactApplications[appSlug];
}
