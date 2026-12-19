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
import jakarta.servlet.http.HttpServletRequest;
import java.net.MalformedURLException;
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



    private static final String DEFAULT_PERSISTENCE_URL = "http://127.0.0.1/smeds-platform-api";
    private URL agroPayPersistenceURL;
    private URL externalIPAddress;

    private ServiceModulesResource serviceModulesResource;
    private UserResource userResource;
    private RoleResource roleResource;
    private LocationResource locationResource;
    private CounterResource counterResource;
    private VehicleResource vehicleResource;
    private UserRoleResource userRoleResource;
    private ProduceReceiptResource produceReceiptResource;
    private BeneficiaryResource beneficiaryResource;
    private BeneficiaryMobileNumberResource beneficiaryMobileNumberResource;
    private BeneficiaryCardResource beneficiaryCardResource;
    private LoadingOrderResource loadingOrderResource;
    private BusinessResource businessResource;
    private ReportResource reportResource;
    private AgroDealerResource agroDealerResource;
    private PaymentVoucherResource paymentVoucherResource;
    private ProvinceResource provinceResource;
    private TownResource townResource;
    private DistrictResource districtResource;
    private BankResource bankResource;
    private BankBranchResource bankBranchResource;
    private OrganizationResource organizationResource;
    private StockMovementResource stockMovementResource;
    private ContractResource contractResource;
    private PaymentScheduleResource paymentScheduleResource;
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
    private CardManagementResource cardManagementResource;
    private InvoiceResource invoiceResource;
    private ProductionAssetResource productionAssetResource;
    private FileResource fileResource;
    private OTPResource otpResource;
    private StoreCustomerResource storeCustomerResource;
    private SaccoResource saccoResource;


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
            System.err.println("ConsoleApplicationCore: JNDI java:global/ads-urls/agro-pay-persistence-url not bound, using " + DEFAULT_PERSISTENCE_URL);
        }
        try {
            if (agroPayPersistenceURL == null) agroPayPersistenceURL = new URL(DEFAULT_PERSISTENCE_URL);
            externalIPAddress = (URL) ctx.lookup("java:global/ads-urls/agropay-external-ip");
        } catch (NamingException e) {
            System.err.println("ConsoleApplicationCore: JNDI java:global/ads-urls/agropay-external-ip not bound");
        } catch (MalformedURLException e) {
            throw new RuntimeException(e);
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
        serviceModulesResource = AgropayPersistenceClientFactory.getInstance().create(ServiceModulesResource.class, url);
        paymentVoucherResource = AgropayPersistenceClientFactory.getInstance().create(PaymentVoucherResource.class, url);
        userResource = AgropayPersistenceClientFactory.getInstance().create(UserResource.class, url);
        roleResource = AgropayPersistenceClientFactory.getInstance().create(RoleResource.class, url);
        locationResource = AgropayPersistenceClientFactory.getInstance().create(LocationResource.class, url);
        counterResource = AgropayPersistenceClientFactory.getInstance().create(CounterResource.class, url);
        vehicleResource = AgropayPersistenceClientFactory.getInstance().create(VehicleResource.class, url);
        userRoleResource = AgropayPersistenceClientFactory.getInstance().create(UserRoleResource.class, url);
        businessResource = AgropayPersistenceClientFactory.getInstance().create(BusinessResource.class, url);
        produceReceiptResource = AgropayPersistenceClientFactory.getInstance().create(ProduceReceiptResource.class, url);
        beneficiaryResource = AgropayPersistenceClientFactory.getInstance().create(BeneficiaryResource.class, url);
        beneficiaryMobileNumberResource = AgropayPersistenceClientFactory.getInstance().create(BeneficiaryMobileNumberResource.class, url);
        loadingOrderResource = AgropayPersistenceClientFactory.getInstance().create(LoadingOrderResource.class, url);
        reportResource = AgropayPersistenceClientFactory.getInstance().create(ReportResource.class, url);
        agroDealerResource = AgropayPersistenceClientFactory.getInstance().create(AgroDealerResource.class, url);
        provinceResource = AgropayPersistenceClientFactory.getInstance().create(ProvinceResource.class, url);
        townResource = AgropayPersistenceClientFactory.getInstance().create(TownResource.class, url);
        districtResource = AgropayPersistenceClientFactory.getInstance().create(DistrictResource.class, url);
        bankResource = AgropayPersistenceClientFactory.getInstance().create(BankResource.class, url);
        bankBranchResource = AgropayPersistenceClientFactory.getInstance().create(BankBranchResource.class, url);
        organizationResource = AgropayPersistenceClientFactory.getInstance().create(OrganizationResource.class, url);
        stockMovementResource = AgropayPersistenceClientFactory.getInstance().create(StockMovementResource.class, url);
        contractResource = AgropayPersistenceClientFactory.getInstance().create(ContractResource.class, url);
        paymentScheduleResource = AgropayPersistenceClientFactory.getInstance().create(PaymentScheduleResource.class, url);
        produceReceiptPaymentResource = AgropayPersistenceClientFactory.getInstance().create(ProduceReceiptPaymentResource.class, url);
        schemeResource = AgropayPersistenceClientFactory.getInstance().create(SchemeResource.class, url);
        inputsResource = AgropayPersistenceClientFactory.getInstance().create(InputsResource.class, url);
        schemeBusinessResource = AgropayPersistenceClientFactory.getInstance().create(SchemeBusinessResource.class, url);
        retailTransactionsResource = AgropayPersistenceClientFactory.getInstance().create(RetailTransactionsResource.class, url);
        inputOrderResource = AgropayPersistenceClientFactory.getInstance().create(InputOrderResource.class, url);
        terminalResource = AgropayPersistenceClientFactory.getInstance().create(TerminalResource.class, url);
        commoditiesResource = AgropayPersistenceClientFactory.getInstance().create(CommoditiesResource.class, url);
        agroServicesResource = AgropayPersistenceClientFactory.getInstance().create(AgroServicesResource.class, url);
        transporterResource = AgropayPersistenceClientFactory.getInstance().create(TransporterResource.class, url);
        deliveryNoteResource = AgropayPersistenceClientFactory.getInstance().create(DeliveryNoteResource.class, url);
        commodityPurchaseResource = AgropayPersistenceClientFactory.getInstance().create(CommodityPurchaseResource.class, url);
        financialProductResource = AgropayPersistenceClientFactory.getInstance().create(FinancialProductResource.class, url);
        agroFinResource = AgropayPersistenceClientFactory.getInstance().create(AgroFinResource.class, url);
        beneficiaryCardResource = AgropayPersistenceClientFactory.getInstance().create(BeneficiaryCardResource.class, url);
        cardManagementResource = AgropayPersistenceClientFactory.getInstance().create(CardManagementResource.class, url);
        invoiceResource = AgropayPersistenceClientFactory.getInstance().create(InvoiceResource.class, url);
        productionAssetResource = AgropayPersistenceClientFactory.getInstance().create(ProductionAssetResource.class, url);
        fileResource = AgropayPersistenceClientFactory.getInstance().create(FileResource.class, url);
        otpResource = AgropayPersistenceClientFactory.getInstance().create(OTPResource.class, url);
        storeCustomerResource = AgropayPersistenceClientFactory.getInstance().create(StoreCustomerResource.class, url);
        storeCustomerResource = AgropayPersistenceClientFactory.getInstance().create(StoreCustomerResource.class, url);
        saccoResource = AgropayPersistenceClientFactory.getInstance().create(SaccoResource.class, url);

    }

    public String generateApplicationExternalAddress(HttpServletRequest request){
        String contextPath = request.getContextPath();
        String serverAddress = request.getServerName();
        String port = String.valueOf(request.getLocalPort());
        String scheme = request.getScheme();
        serverAddress = scheme+"://"+serverAddress+":"+port+"/"+contextPath+"agropay-persistence";
        return serverAddress;
    }

    public StoreCustomerResource getStoreCustomerResource() {
        return storeCustomerResource;
    }

    public SaccoResource getSaccoResource() {
        return saccoResource;
    }

    public OTPResource getOtpResource() {
        return otpResource;
    }

    public FileResource getFileResource() {
        return fileResource;
    }

    public BeneficiaryMobileNumberResource getBeneficiaryMobileNumberResource() {
        return beneficiaryMobileNumberResource;
    }

    public ProductionAssetResource getProductionAssetResource() {
        return productionAssetResource;
    }

    public InvoiceResource getInvoiceResource() {
        return invoiceResource;
    }

    public CardManagementResource getCardManagementResource() {
        return cardManagementResource;
    }

    public BeneficiaryCardResource getBeneficiaryCardResource() {
        return beneficiaryCardResource;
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

    public PaymentScheduleResource getBankPaymentScheduleResource() {
        return paymentScheduleResource;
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
                roleId =  Long.parseLong(temp);

                RestResponse<Role> restResponse = roleResource.getRole(roleId);
                if(restResponse.isSuccess()){
                    role = restResponse.getPayload();
                }

                ur = new UserRole();
                ur.setUserId(userId);
                ur.setRoleId(roleId);
                ur.setRole(role);
                ur.setActive(true);
                ur.setCreatedBy(creator.getUserId());
                ur.setCreationTime(new Timestamp(System.currentTimeMillis()));

                roleResource.createUserRole(ur);
            }
        } catch (Exception ex) {
            ex.printStackTrace();
        }
    }

    public List<Location> getLocations() {
        List<Location> result = null;
        RestResponse<DataTransferList<Location>> restResponse = locationResource.getLocations("",true);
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

    public PaymentVoucherResource getPaymentVoucherResource() {
        return paymentVoucherResource;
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
