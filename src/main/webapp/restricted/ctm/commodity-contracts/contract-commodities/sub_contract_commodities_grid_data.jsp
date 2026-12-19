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
<%@ page import="com.ads.agropay.persistence.views.*" %>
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
    InputType inputType = null;
    // define variables from incoming columnValuesArray
    Contract contract = (Contract) session.getAttribute(Contract.class.getName());
    String currentCommoditiesQuery = null;
    String distributorQuery = null;
    long commodityTraderId = 0;
    if(contract!=null) {
        List<Commodity> availableContractCommodities = new ArrayList<>();
        //we need to pick up the products that this contract may be associated with
        //the contractor or client may be the one providing the products. How do we deduce which products to bring up?
        CommoditiesResource commoditiesResource = ConsoleApplicationCore.getInstance().getCommoditiesResource();
        ContractResource contractResource = ConsoleApplicationCore.getInstance().getContractResource();
        //if this is a input contract, we can go to the input products table
        currentCommoditiesQuery = "SELECT count(*) AS records, cfp.contractPrice,cfp.commissionValue FROM contract_commodities cfp, commodities_catalog cc " +
                " WHERE cfp.contractId = ? " +
                " AND cfp.commodityId = ? "+
                " AND cfp.commodityId = cc.commodityId ";
        if(com.ads.agropay.persistence.views.enums.ServicesType.resolve(contract.getContractType())==ServicesType.COMMODITY_PURCHASING) {
            commodityTraderId = contract.getClientId();
        }else if(com.ads.agropay.persistence.views.enums.ServicesType.resolve(contract.getContractType())==ServicesType.COMMODITY_SUPPLY){
            commodityTraderId = contract.getContractorId();
        }
        currentCommoditiesQuery =  currentCommoditiesQuery + " AND cc.commodityTraderId = "+ commodityTraderId;
        Organization productOwner = null;
        Long contractId = contract.getContractId();
        Long providerId = contract.getContractorId();
        RestResponse<DataTransferList<Commodity>> restResponse = contractResource.getContractCommodities(contractId);
        if(restResponse!=null && restResponse.isSuccess()) {
            List<Commodity> commodityList = restResponse.getPayload().getValues();
            availableContractCommodities.addAll(commodityList);
        }

        if (contract instanceof CommodityPurchaseContract) {
            //With an CommodityPurchaseContract, the product owner is a company who receives purchase services from other companies. He is the client.
            productOwner = contract.getClient();
        } else if (contract instanceof CommoditySupplyContract) {
            //With an CommoditySupplyContract, the product owner is supplying products to other companies.
            productOwner = contract.getContractor();
        }

        if(productOwner!=null){
            commodities = commoditiesResource.getAllCommoditiesByTrader(productOwner.getOrganizationId()).getPayload().getValues();
            availableContractCommodities.addAll(commodities);
        }


        try {
            SimpleDateFormat dateFormat = new SimpleDateFormat("dd/MM/yy HH:mm:ss");
            String commodityName;
            DateTime registrationDate;
            String contextPath = application.getContextPath();
            Long productId = null;
            String img = null;
            int checked = 0;
            connection = DatabaseConnector.getConnection();
            preparedStatement = connection.prepareStatement(currentCommoditiesQuery);
            preparedStatement.setLong(1, contract.getContractId());
            int records = 0;
            double contractPrice = 0;
            double commissionValue = 0;
            double unitPrice = 0;
            out.println("<rows>");
            for (Commodity commodity : availableContractCommodities) {
                productId = commodity.getProductId();
                System.out.println("productId = " + productId);
                checked = 0;
                preparedStatement.setLong(2, productId);
                resultSet = preparedStatement.executeQuery();
                while (resultSet.next()) {
                    records = resultSet.getInt("records");
                    contractPrice = resultSet.getDouble("contractPrice");
                    commissionValue = resultSet.getDouble("commissionValue");
                    checked = records > 0 ? 1 : 0;
                }
                resultSet.close();
                resultSet = null;
                commodityName = commodity.getProductName();
                registrationDate = new DateTime(commodity.getCreationTime());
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
                out.println(commodityName);
                out.println("</cell>");
                out.println("<cell>");
                out.println(dateFormat.format(registrationDate.toDate()));
                out.println("</cell>");
                out.println("<cell>" + checked + "</cell>");
                out.println("<cell>");
                out.println("K" + CurrencyFormatter.format(commissionValue, true));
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
    }else{
        out.println("<rows>");
        out.write("</rows>");
    }

%>
