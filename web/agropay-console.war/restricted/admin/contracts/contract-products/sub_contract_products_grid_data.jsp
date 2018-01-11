<%--
  Created by IntelliJ IDEA.
  User: marcus.achiume
  Date: Jul 20, 2010
  Time: 1:01:41 PM
  To change this template use File | Settings | File Templates.
--%>

<%@ page import="com.ads.agropay.console.services.ConsoleApplicationCore" %>
<%@ page import="com.ads.agropay.console.services.DatabaseConnector" %>
<%@ page import="com.ads.agropay.persistence.rest.resources.CommoditiesResource" %>
<%@ page import="com.ads.agropay.persistence.rest.resources.ContractResource" %>
<%@ page import="com.ads.agropay.persistence.rest.resources.FinancialProductResource" %>
<%@ page import="com.ads.agropay.persistence.rest.resources.InputsResource" %>
<%@ page import="com.ads.agropay.persistence.views.*" %>
<%@ page import="com.ads.agropay.persistence.views.enums.ProductType" %>
<%@ page import="com.ads.agropay.persistence.views.enums.ServicesType" %>
<%@ page import="org.joda.time.DateTime" %>
<%@ page import="java.sql.Connection" %>
<%@ page import="java.sql.PreparedStatement" %>
<%@ page import="java.sql.ResultSet" %>
<%@ page import="java.sql.SQLException" %>
<%@ page import="java.text.SimpleDateFormat" %>
<%@ page import="java.util.ArrayList" %>
<%@ page import="java.util.List" %>


<%
    // set content type and xml tag
    response.addHeader("Expires","-1");
    response.addHeader("Pragma","no-cache");
    response.setContentType("text/xml");

    Connection connection = null;
    PreparedStatement preparedStatement = null;
    ResultSet resultSet = null;
    List<FinancialProduct> financialProducts = new ArrayList<>();
    List<Commodity> commodities = new ArrayList<>();
    List<Input> inputs = new ArrayList<>();
    InputType inputType = null;
    // define variables from incoming columnValuesArray
    Contract contract = (Contract) session.getAttribute(Contract.class.getName());
    System.out.println("contract.getClass().getName() ==> " + contract.getClass().getName());
    String contractEngagementsQuery = null;
    if(contract!=null) {
        List<ProductBase> availableContractProducts = new ArrayList<>();
        //we need to pick up the products that this contract may be associated with
        //the contractor or client may be the one providing the products. How do we deduce which products to bring up?
        ServicesType servicesType = contract.getContractType();
        ProductType productType = contract.getProductType();
        FinancialProductResource financialProductResource = ConsoleApplicationCore.getInstance().getFinancialProductResource();
        CommoditiesResource commoditiesResource = ConsoleApplicationCore.getInstance().getCommoditiesResource();
        InputsResource inputsResource = ConsoleApplicationCore.getInstance().getInputsResource();
        ContractResource contractResource = ConsoleApplicationCore.getInstance().getContractResource();

        if (contract instanceof FinancialServiceAbstractContract) {
            //if this is a finance contract, we can go to the financial products table
            contractEngagementsQuery = "SELECT count(*) AS records FROM contract_financial_products cfp " +
                    " WHERE cfp.contractId = ? " +
                    " AND cfp.productId = ? ";

       


            //this could either be a banking or financial services product
            //financialProductResource.getAllProductsForOrganization()

        } else if (contract instanceof ServiceAbstractContract) {
            //if this is a service contract
            if (contract instanceof AgencyServiceContract) {
                //so it is an agency contract so get the agent and the client
                Organization productOwner = contract.getClient();
                if (productOwner instanceof Bank || productOwner instanceof FinancialServiceProvider) {
                    //this is a financial product
                    contractEngagementsQuery = "SELECT count(*) AS records FROM contract_financial_products cfp " +
                            " WHERE cfp.contractId = ? " +
                            " AND cfp.productId = ? ";
                    financialProducts = financialProductResource.getAllProductsForOrganization(productOwner.getOrganizationId()).getPayload().getValues();
                    for (FinancialProduct financialProduct : financialProducts) {
                        availableContractProducts.add(financialProduct);
                    }
                }
            }

        } else if (contract instanceof CommodityAbstractContract) {
            //if this is a commodity contract, we can go to the commodity products table
            contractEngagementsQuery = "SELECT count(*) AS records FROM contract_commodities cfp " +
                    " WHERE cfp.contractId = ? " +
                    " AND cfp.commodityId = ? ";
            Organization productOwner = null;
            if(contract instanceof CommodityPurchaseContract){
                //With a CommodityPurchaseContract, the product owner is a commodity trader who is buying crops
                productOwner = contract.getClient();
            }else if(contract instanceof CommoditySupplyContract){
                //With a CommoditySupplyContract, the product owner here is an agent who is some kind of buyer. They are supplying products to a trade
                productOwner = contract.getContractor();
            }
            if(productOwner!=null){
                //now lets get the products that belong to this company as listed in the catalog
                commodities = commoditiesResource.getAllCommoditiesByTrader(productOwner.getOrganizationId()).getPayload().getValues();
                for (Commodity commodity : commodities) {
                    availableContractProducts.add(commodity);
                }
            }

        } else if (contract instanceof InputAbstractContract) {
            //if this is a input contract, we can go to the input products table
            contractEngagementsQuery = "SELECT count(*) AS records FROM contract_inputs cfp " +
                    " WHERE cfp.contractId = ? " +
                    " AND cfp.inputId = ? ";
            Organization productOwner = null;
            Long contractId = contract.getContractId();
            Long providerId = contract.getContractorId();
            RestResponse<DataTransferList<Input>> restResponse = contractResource.getContractInputs(contractId,providerId);
            if(restResponse!=null && restResponse.isSuccess()) {
                List<Input> inputList = restResponse.getPayload().getValues();
              /*  for (Input input : inputList) {
                    ProductBase productBase = new ProductBase();
                    productBase.setProductId(input.getProductId());
                    productBase.setProductName(input.getProductName());
                    availableContractProducts.add(productBase);
                }*/
                if (contract instanceof InputDistributionContract) {
                    //With an InputDistributionContract, the product owner is a company who receives distribution services from other companies. He is the client.
                    productOwner = contract.getClient();
                } else if (contract instanceof InputSupplyContract) {
                    //With an InputSupplyContract, the product owner is supplying products to other companies.
                    productOwner = contract.getContractor();
                }
                availableContractProducts.addAll(inputList);
            }
            /*if(productOwner!=null){
                inputs = inputsResource.getAllInputsBySupplier(productOwner.getOrganizationId()).getPayload().getValues();
                for (Input input : inputs) {
                    availableContractProducts.add(input);
                }
            }*/
        }
        String posStart = request.getParameter("posStart");
        if (posStart == null) {
            posStart = "0";
        }

        String count = request.getParameter("count");
        if (count == null) {
            count = "100";
        }

        try {
            SimpleDateFormat dateFormat = new SimpleDateFormat("dd/MM/yy HH:mm:ss");
            String productName;
            DateTime registrationDate;
            String contextPath = application.getContextPath();
            Long productId = null;
            String img = null;
            int checked = 0;
            connection = DatabaseConnector.getConnection();
            if (contractEngagementsQuery != null) {
                preparedStatement = connection.prepareStatement(contractEngagementsQuery);
                preparedStatement.setLong(1, contract.getContractId());
            }
            int records = 0;
            out.println("<rows total_count='" + availableContractProducts.size() + "' pos='" + posStart + "'>");
            for (ProductBase product : availableContractProducts) {
                productId = product.getProductId();
                checked = 0;
                if(preparedStatement !=null) {
                    preparedStatement.setLong(2, productId);
                    resultSet = preparedStatement.executeQuery();
                    while (resultSet.next()) {
                        records = resultSet.getInt("records");
                        checked = records > 0 ? 1 : 0;
                    }
                    resultSet.close();
                    resultSet = null;
                }
                productName = product.getProductName();
                registrationDate = new DateTime(product.getCreationTime());
                if (checked>0) {
                    img = contextPath + "/dhtmlx/datagrid/codebase/imgs/green.gif";
                } else {
                    img = contextPath + "/dhtmlx/datagrid/codebase/imgs/red.gif";
                }

                out.println("<row id='" + productId + "'>");
                out.println("<cell>");
                out.println(img);
                out.println("</cell>");
                out.println("<cell>");
                out.println(productName);
                out.println("</cell>");
                out.println("<cell>");
                out.println(productType.getReadableValue());
                out.println("</cell>");
                out.println("<cell>");
                out.println(dateFormat.format(registrationDate.toDate()));
                out.println("</cell>");
                out.println("<cell>" + checked + "</cell>");
                out.println("</row>");
            }

            out.write("</rows>");
        } catch (Throwable ex) {
            ex.printStackTrace();
        } finally {

            try {
                if (resultSet != null)
                    resultSet.close();
                if (preparedStatement != null)
                    preparedStatement.close();
                if (connection != null)
                    connection.close();


            } catch (SQLException sqe) {
                sqe.printStackTrace();
            }

        }
    }

%>
