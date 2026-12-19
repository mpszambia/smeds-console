<%--
  Created by IntelliJ IDEA.
  User: marcus.achiume
  Date: Jul 20, 2010
  Time: 1:01:41 PM
  To change this template use File | Settings | File Templates.
--%>

<%@ page import="com.ads.agropay.console.services.ConsoleApplicationCore" %>
<%@ page import="com.ads.agropay.console.services.DatabaseConnector" %>
<%@ page import="com.ads.agropay.persistence.rest.resources.ContractResource" %>
<%@ page import="com.ads.agropay.persistence.rest.resources.InputsResource" %>
<%@ page import="com.ads.agropay.persistence.views.*" %>
<%@ page import="com.ads.agropay.persistence.views.enums.ProductType" %>
<%@ page import="com.ads.agropay.persistence.views.enums.ServicesType" %>
<%@ page import="com.mps.util.CurrencyFormatter" %>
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
    String currentInputsQuery = null;
    String distributorQuery = null;
    long distributorId = 0;
    if(contract!=null) {
        List<Input> availableContractInputs = new ArrayList<>();
        //we need to pick up the products that this contract may be associated with
        //the contractor or client may be the one providing the products. How do we deduce which products to bring up?
        ServicesType servicesType = contract.getContractType();
        ProductType productType = contract.getProductType();
        InputsResource inputsResource = ConsoleApplicationCore.getInstance().getInputsResource();
        ContractResource contractResource = ConsoleApplicationCore.getInstance().getContractResource();
        //if this is a input contract, we can go to the input products table
        currentInputsQuery = "SELECT count(*) AS records, cfp.contractPrice,ic.catalogPrice FROM contract_inputs cfp, inputs_catalog ic " +
                " WHERE cfp.contractId = ? " +
                " AND cfp.inputId = ? "+
                " AND cfp.inputId = ic.inputId ";
        if(com.ads.agropay.persistence.views.enums.ServicesType.resolve(contract.getContractType())==ServicesType.INPUT_DISTRIBUTION) {
            distributorId = contract.getClientId();
        }else if(com.ads.agropay.persistence.views.enums.ServicesType.resolve(contract.getContractType())==ServicesType.INPUT_SUPPLY){
            distributorId = contract.getContractorId();
        }
        currentInputsQuery =  currentInputsQuery + " AND ic.distributorId = "+distributorId;
        Organization productOwner = null;
        Long contractId = contract.getContractId();
        Long providerId = contract.getContractorId();
        RestResponse<DataTransferList<Input>> restResponse = contractResource.getContractInputs(contractId,providerId);
        if(restResponse!=null && restResponse.isSuccess()) {
            List<Input> inputList = restResponse.getPayload().getValues();
            availableContractInputs.addAll(inputList);
        }

        if (contract instanceof InputDistributionContract) {
            //With an InputDistributionContract, the product owner is a company who receives distribution services from other companies. He is the client.
            productOwner = contract.getClient();
        } else if (contract instanceof InputSupplyContract) {
            //With an InputSupplyContract, the product owner is supplying products to other companies.
            productOwner = contract.getContractor();
        }

        if(productOwner!=null){
            inputs = inputsResource.getAllInputsInCatalog(productOwner.getOrganizationId()).getPayload().getValues();
            availableContractInputs.addAll(inputs);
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
            if (currentInputsQuery != null) {
                preparedStatement = connection.prepareStatement(currentInputsQuery);
                preparedStatement.setLong(1, contract.getContractId());
            }
            int records = 0;
            double contractPrice = 0;
            double catalogPrice = 0;
            double unitPrice = 0;
            out.println("<rows total_count='" + availableContractInputs.size() + "' pos='" + posStart + "'>");
            for (Input input : availableContractInputs) {
                productId = input.getProductId();
                unitPrice = input.getUnitPrice();
                checked = 0;
                if(preparedStatement !=null) {
                    preparedStatement.setLong(2, productId);
                    resultSet = preparedStatement.executeQuery();
                    while (resultSet.next()) {
                        records = resultSet.getInt("records");
                        contractPrice = resultSet.getDouble("contractPrice");
                        catalogPrice = resultSet.getDouble("catalogPrice");
                        checked = records > 0 ? 1 : 0;
                    }
                    resultSet.close();
                    resultSet = null;
                }
                productName = input.getProductName();
                registrationDate = new DateTime(input.getCreationTime());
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
                out.println(input.getInputType().getTypeName());
                out.println("</cell>");
                out.println("<cell>");
                out.println(dateFormat.format(registrationDate.toDate()));
                out.println("</cell>");
                out.println("<cell>" + checked + "</cell>");
                out.println("<cell>");
                out.println("K" + CurrencyFormatter.format(unitPrice, true));
                out.println("</cell>");
                out.println("<cell>");
                out.println("K" + CurrencyFormatter.format(catalogPrice, true));
                out.println("</cell>");
                out.println("<cell>");
                if(checked>0) {
                    out.println("K" + CurrencyFormatter.format(contractPrice, true));
                }else{
                    out.println("-");
                }
                out.println("</cell>");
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
