package com.ads.agropay.console.services;


import com.ads.agropay.persistence.rest.resources.*;
import com.ads.agropay.persistence.security.views.Location;
import com.ads.agropay.persistence.security.views.Role;
import com.ads.agropay.persistence.security.views.User;
import com.ads.agropay.persistence.security.views.UserRole;
import com.ads.agropay.persistence.views.DataTransferList;
import com.ads.agropay.persistence.views.RestResponse;
import com.ads.agropay.persistence.views.Vehicle;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.beans.factory.annotation.Qualifier;
import org.springframework.stereotype.Service;

import javax.naming.Context;
import javax.naming.InitialContext;
import javax.naming.NamingException;
import javax.servlet.http.HttpServletRequest;
import java.net.URL;
import java.sql.Timestamp;
import java.util.ArrayList;
import java.util.Enumeration;
import java.util.List;
import java.util.StringTokenizer;

/**
 * Created by marcus on 1/26/2015.
 */
@Service
public class ConsoleApplicationCore {
    private static ConsoleApplicationCore ourInstance = new ConsoleApplicationCore();


    @Autowired
    @Qualifier("externalIPAddress")
    private URL externalIPAddress;

    private URL agroPayPersistenceURL;

    private ServiceModulesResource serviceModulesResource;
    private UserResource userResource;
    private RoleResource roleResource;
    private LocationResource locationResource;
    private CounterResource counterResource;
    private VehicleResource vehicleResource;
    private UserRoleResource userRoleResource;
    private ProduceReceiptResource produceReceiptResource;
    private BeneficiaryResource beneficiaryResource;
    private LoadingOrderResource loadingOrderResource;
    private BusinessResource businessResource;
    private ReportResource reportResource;
    private AgroDealerResource agroDealerResource;
    private BankConfirmationListResource bankConfirmationListResource;
    private ProvinceResource provinceResource;
    private TownResource townResource;
    private DistrictResource districtResource;
    private BankResource bankResource;
    private BankBranchResource bankBranchResource;
    private OrganizationResource organizationResource;
    private StockMovementResource stockMovementResource;
    private ContractResource contractResource;
    private BankPaymentScheduleResource bankPaymentScheduleResource;
    private ProduceReceiptPaymentResource produceReceiptPaymentResource;
    private SchemeResource schemeResource;
    private InputsResource inputsResource;
    private CommoditiesResource commoditiesResource;
    private AgroServicesResource agroServicesResource;
    private RetailTransactionsResource retailTransactionsResource;
    private SchemeBusinessResource schemeBusinessResource;
    private InputOrderResource inputOrderResource;
    private TerminalResource terminalResource;
    private TransporterResource transporterResource;
    private DeliveryNoteResource deliveryNoteResource;
    private CommodityPurchaseResource commodityPurchaseResource;
    private FinancialProductResource financialProductResource;
    private AgroFinResource agroFinResource;


    public static ConsoleApplicationCore getInstance() {
        if(ourInstance==null){
            ourInstance = new ConsoleApplicationCore();
        }
        return ourInstance;
    }

    private ConsoleApplicationCore() {
        Context ctx = null;
        try {
            ctx = new InitialContext();
            agroPayPersistenceURL = (URL) ctx.lookup("java:global/ads-urls/agro-pay-persistence-url");
        } catch (NamingException e) {
            e.printStackTrace();
        }
        initializeResources();
    }


    public URL getAgroPayPersistenceURL() {
        return agroPayPersistenceURL;
    }


    public URL getExternalIPAddress() {
        return externalIPAddress;
    }

    private void initializeResources() {
        System.out.println("ConsoleApplicationCore.initializeResources");
        System.out.println("-->agroPayPersistenceURL = " + agroPayPersistenceURL);
        String url = agroPayPersistenceURL.toString();
        serviceModulesResource = RootProxyFactory.getInstance().create(ServiceModulesResource.class, url);
        bankConfirmationListResource = RootProxyFactory.getInstance().create(BankConfirmationListResource.class, url);
        userResource = RootProxyFactory.getInstance().create(UserResource.class, url);
        roleResource = RootProxyFactory.getInstance().create(RoleResource.class, url);
        locationResource = RootProxyFactory.getInstance().create(LocationResource.class, url);
        counterResource = RootProxyFactory.getInstance().create(CounterResource.class, url);
        vehicleResource = RootProxyFactory.getInstance().create(VehicleResource.class, url);
        userRoleResource = RootProxyFactory.getInstance().create(UserRoleResource.class, url);
        businessResource = RootProxyFactory.getInstance().create(BusinessResource.class, url);
        produceReceiptResource = RootProxyFactory.getInstance().create(ProduceReceiptResource.class, url);
        beneficiaryResource = RootProxyFactory.getInstance().create(BeneficiaryResource.class, url);
        loadingOrderResource = RootProxyFactory.getInstance().create(LoadingOrderResource.class, url);
        reportResource = RootProxyFactory.getInstance().create(ReportResource.class, url);
        agroDealerResource = RootProxyFactory.getInstance().create(AgroDealerResource.class, url);
        provinceResource = RootProxyFactory.getInstance().create(ProvinceResource.class, url);
        townResource = RootProxyFactory.getInstance().create(TownResource.class, url);
        districtResource = RootProxyFactory.getInstance().create(DistrictResource.class, url);
        bankResource = RootProxyFactory.getInstance().create(BankResource.class, url);
        bankBranchResource = RootProxyFactory.getInstance().create(BankBranchResource.class, url);
        organizationResource = RootProxyFactory.getInstance().create(OrganizationResource.class, url);
        stockMovementResource = RootProxyFactory.getInstance().create(StockMovementResource.class, url);
        contractResource = RootProxyFactory.getInstance().create(ContractResource.class, url);
        bankPaymentScheduleResource = RootProxyFactory.getInstance().create(BankPaymentScheduleResource.class, url);
        produceReceiptPaymentResource = RootProxyFactory.getInstance().create(ProduceReceiptPaymentResource.class, url);
        schemeResource = RootProxyFactory.getInstance().create(SchemeResource.class, url);
        inputsResource = RootProxyFactory.getInstance().create(InputsResource.class, url);
        schemeBusinessResource = RootProxyFactory.getInstance().create(SchemeBusinessResource.class, url);
        retailTransactionsResource = RootProxyFactory.getInstance().create(RetailTransactionsResource.class, url);
        inputOrderResource = RootProxyFactory.getInstance().create(InputOrderResource.class, url);
        terminalResource = RootProxyFactory.getInstance().create(TerminalResource.class, url);
        commoditiesResource = RootProxyFactory.getInstance().create(CommoditiesResource.class, url);
        agroServicesResource = RootProxyFactory.getInstance().create(AgroServicesResource.class, url);
        transporterResource = RootProxyFactory.getInstance().create(TransporterResource.class, url);
        deliveryNoteResource = RootProxyFactory.getInstance().create(DeliveryNoteResource.class, url);
        commodityPurchaseResource = RootProxyFactory.getInstance().create(CommodityPurchaseResource.class, url);
        financialProductResource = RootProxyFactory.getInstance().create(FinancialProductResource.class, url);
        agroFinResource = RootProxyFactory.getInstance().create(AgroFinResource.class, url);

    }

    public AgroFinResource getAgroFinResource() {
        return agroFinResource;
    }

    public FinancialProductResource getFinancialProductResource() {
        return financialProductResource;
    }

    public CommodityPurchaseResource getCommodityPurchaseResource() {
        return commodityPurchaseResource;
    }

    public DeliveryNoteResource getDeliveryNoteResource() {
        return deliveryNoteResource;
    }

    public TransporterResource getTransporterResource() {
        return transporterResource;
    }

    public AgroServicesResource getAgroServicesResource() {
        return agroServicesResource;
    }

    public CommoditiesResource getCommoditiesResource() {
        return commoditiesResource;
    }

    public TerminalResource getTerminalResource() {
        return terminalResource;
    }

    public InputOrderResource getInputOrderResource() {
        return inputOrderResource;
    }

    public RetailTransactionsResource getRetailTransactionsResource() {
        return retailTransactionsResource;
    }

    public SchemeBusinessResource getSchemeBusinessResource() {
        return schemeBusinessResource;
    }


    public InputsResource getInputsResource() {
        return inputsResource;
    }

    public SchemeResource getSchemeResource() {
        return schemeResource;
    }

    public ProduceReceiptPaymentResource getProduceReceiptPaymentResource() {
        return produceReceiptPaymentResource;
    }

    public BankPaymentScheduleResource getBankPaymentScheduleResource() {
        return bankPaymentScheduleResource;
    }

    public ContractResource getContractResource() {
        return contractResource;
    }

    public OrganizationResource getOrganizationResource() {
        return organizationResource;
    }

    public BankResource getBankResource() {
        return bankResource;
    }

    public BankBranchResource getBankBranchResource() {
        return bankBranchResource;
    }



    public BeneficiaryResource getBeneficiaryResource() {
        return beneficiaryResource;
    }

    public ProduceReceiptResource getProduceReceiptResource() {
        return produceReceiptResource;
    }


    public LocationResource getLocationResource() {
        return locationResource;
    }

    public CounterResource getCounterResource() {
        return counterResource;
    }

    public VehicleResource getVehicleResource() {
        return vehicleResource;
    }

    public ServiceModulesResource getServiceModulesResource() {
        return serviceModulesResource;
    }

    public UserResource getUserResource() {
        return userResource;
    }

   public Vehicle getRegisteredVehicle(String licensePlate, boolean checkActiveOFR) {
        Vehicle vehicle = new Vehicle();
        RestResponse<Vehicle> response = vehicleResource.getVehicleByVehicleNumber(licensePlate);
        if (response.isSuccess()) {
            vehicle = response.getPayload();
        }
        return vehicle;
    }

    public User getUser(long userId) {
        return userResource.getUserById(userId);
    }

    public BusinessResource getBusinessResource() {
        return businessResource;
    }

    public Role getRole(long roleId) {
        RestResponse<Role> restResponse = roleResource.getRole(roleId);
        if(restResponse.isSuccess()){
            return restResponse.getPayload();
        }else{
            return new Role();
        }
    }

    public Role getRoleByCode(String roleCode) {
        RestResponse<Role> restResponse = roleResource.getRoleByCode(roleCode);
        if(restResponse.isSuccess()){
            return restResponse.getPayload();
        }else{
            return new Role();
        }
    }

    public long createUser(User user) {
        System.out.println("ConsoleApplicationCore.createUser");
        return userResource.createUser(user);
    }

    public void createUserProfile(HttpServletRequest request, User creator, long userId) {
        System.out.println("ConsoleApplicationCore.createUserProfile");
        try {
            //we need the roles this user has been assigned, his user id, and
            Enumeration params = request.getParameterNames();
            while (params.hasMoreElements()) {
                String parameter = (String) params.nextElement();
                String value = request.getParameter(parameter);
            }
            String defaultRole = request.getParameter("defaultRole");
            String profile = request.getParameter("profile");
            StringTokenizer tokenizer = new StringTokenizer(profile, ".");
            long roleId;
            UserRole ur;
            Role role = null;
            while (tokenizer.hasMoreTokens()) {
                String temp = tokenizer.nextToken();
                roleId = new Long(temp);

                RestResponse<Role> restResponse = roleResource.getRole(roleId);
                if(restResponse.isSuccess()){
                    role = restResponse.getPayload();
                }

                ur = new UserRole();
                ur.setUserId(userId);
                ur.setRoleId(roleId);
                ur.setRole(role);
                if (temp.equalsIgnoreCase(defaultRole))
                    ur.setDefaultRole(true);
                else
                    ur.setDefaultRole(false);
                ur.setLatest(true);
                ur.setActive(true);
                ur.setCreatedBy(creator.getUserId());
                ur.setCreationDate(new Timestamp(System.currentTimeMillis()));

                roleResource.createUserRole(ur);
            }
        } catch (Exception ex) {
            ex.printStackTrace();
        }
    }

    public List<Location> getLocations() {
        List<Location> result = null;
        RestResponse<DataTransferList<Location>> restResponse = locationResource.getLocations(true);
        if(restResponse.isSuccess()){
            DataTransferList<Location> dataTransferList = restResponse.getPayload();
            result = dataTransferList.getValues();
            return restResponse.getPayload().getValues();
        }else{
            return new ArrayList<>();
        }
    }

    public RoleResource getRoleResource() {
        return roleResource;
    }

    public UserRoleResource getUserRoleResource() {
        return userRoleResource;
    }

    public LoadingOrderResource getLoadingOrderResource() {
        return loadingOrderResource;
    }

    public AgroDealerResource getAgroDealerResource() {
        return agroDealerResource;
    }

   public ReportResource getReportResource() {
        return reportResource;
    }

    public BankConfirmationListResource getBankConfirmationListResource() {
        return bankConfirmationListResource;
    }

    public DistrictResource getDistrictResource() {
        return districtResource;
    }

    public ProvinceResource getProvinceResource() {
        return provinceResource;
    }

    public TownResource getTownResource() {
        return townResource;
    }

    public StockMovementResource getStockMovementResource() {
        return stockMovementResource;
    }
}
