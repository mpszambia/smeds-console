package com.ads.agropay.console.services;


import com.ads.agropay.persistence.rest.resources.*;
import com.ads.agropay.persistence.security.views.Location;
import com.ads.agropay.persistence.security.views.Role;
import com.ads.agropay.persistence.security.views.User;
import com.ads.agropay.persistence.security.views.UserRole;
import com.ads.agropay.persistence.views.DataTransferList;
import com.ads.agropay.persistence.views.RestResponse;
import com.ads.agropay.persistence.views.Vehicle;
import org.apache.http.client.HttpClient;
import org.apache.http.conn.ClientConnectionManager;
import org.apache.http.impl.client.DefaultHttpClient;
import org.apache.http.impl.conn.tsccm.ThreadSafeClientConnManager;
import org.jboss.resteasy.client.ClientExecutor;
import org.jboss.resteasy.client.ProxyFactory;
import org.jboss.resteasy.client.core.executors.ApacheHttpClient4Executor;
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
    private ProductResource productResource;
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
        ClientConnectionManager cm = new ThreadSafeClientConnManager();
        HttpClient httpClient = new DefaultHttpClient(cm);
        ClientExecutor executor = new ApacheHttpClient4Executor(httpClient);
        String url = agroPayPersistenceURL.toString();

        serviceModulesResource = ProxyFactory.create(ServiceModulesResource.class, url,executor);
        bankConfirmationListResource = ProxyFactory.create(BankConfirmationListResource.class, url,executor);
        userResource = ProxyFactory.create(UserResource.class, url,executor);
        roleResource = ProxyFactory.create(RoleResource.class, url,executor);
        locationResource = ProxyFactory.create(LocationResource.class, url,executor);
        counterResource = ProxyFactory.create(CounterResource.class, url,executor);
        vehicleResource = ProxyFactory.create(VehicleResource.class, url,executor);
        userRoleResource = ProxyFactory.create(UserRoleResource.class, url,executor);
        businessResource = ProxyFactory.create(BusinessResource.class, url, executor);
        produceReceiptResource = ProxyFactory.create(ProduceReceiptResource.class, url, executor);
        beneficiaryResource = ProxyFactory.create(BeneficiaryResource.class, url, executor);
        loadingOrderResource = ProxyFactory.create(LoadingOrderResource.class, url, executor);
        reportResource = ProxyFactory.create(ReportResource.class, url,executor);
        agroDealerResource = ProxyFactory.create(AgroDealerResource.class, url, executor);
        provinceResource = ProxyFactory.create(ProvinceResource.class, url, executor);
        townResource = ProxyFactory.create(TownResource.class, url, executor);
        districtResource = ProxyFactory.create(DistrictResource.class, url, executor);
        bankResource = ProxyFactory.create(BankResource.class, url, executor);
        bankBranchResource = ProxyFactory.create(BankBranchResource.class, url, executor);
        organizationResource = ProxyFactory.create(OrganizationResource.class, url, executor);
        stockMovementResource = ProxyFactory.create(StockMovementResource.class, url, executor);
        contractResource = ProxyFactory.create(ContractResource.class, url, executor);
        bankPaymentScheduleResource = ProxyFactory.create(BankPaymentScheduleResource.class, url, executor);
        produceReceiptPaymentResource = ProxyFactory.create(ProduceReceiptPaymentResource.class, url, executor);
        schemeResource = ProxyFactory.create(SchemeResource.class, url, executor);
        inputsResource = ProxyFactory.create(InputsResource.class, url, executor);
        schemeBusinessResource = ProxyFactory.create(SchemeBusinessResource.class, url, executor);
        productResource = ProxyFactory.create(ProductResource.class, url, executor);
        retailTransactionsResource = ProxyFactory.create(RetailTransactionsResource.class, url, executor);
        inputOrderResource = ProxyFactory.create(InputOrderResource.class, url, executor);
        terminalResource = ProxyFactory.create(TerminalResource.class, url, executor);
        commoditiesResource = ProxyFactory.create(CommoditiesResource.class, url, executor);
        agroServicesResource = ProxyFactory.create(AgroServicesResource.class, url, executor);
        transporterResource = ProxyFactory.create(TransporterResource.class, url, executor);
        deliveryNoteResource = ProxyFactory.create(DeliveryNoteResource.class, url, executor);
        commodityPurchaseResource = ProxyFactory.create(CommodityPurchaseResource.class, url, executor);
        financialProductResource = ProxyFactory.create(FinancialProductResource.class, url, executor);
        agroFinResource = ProxyFactory.create(AgroFinResource.class, url, executor);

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

    public ProductResource getProductResource() {
        return productResource;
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
