<%@ taglib prefix="util" uri="mps-util" %>
<%@ page import="com.ads.agropay.agrofin.connector.core.dto.products.LoanProduct" %>
<%@ page import="com.ads.agropay.console.services.ConsoleApplicationCore" %>
<%@ page import="com.ads.agropay.persistence.rest.resources.AgroFinResource" %>
<%@ page import="com.ads.agropay.persistence.rest.resources.FinancialProductResource" %>
<%@ page import="com.ads.agropay.persistence.security.views.User" %>
<%@ page import="com.ads.agropay.persistence.views.Contract" %>
<%@ page import="com.ads.agropay.persistence.views.FinancialProduct" %>
<%@ page import="com.ads.agropay.persistence.views.Service" %>
<%@ page import="com.ads.agropay.persistence.views.enums.FinancialProductType" %>
<%@ page import="com.ads.agropay.persistence.views.enums.ServicesType" %>
<%@ page import="java.sql.Timestamp" %>
<%@ page import="java.text.DecimalFormat" %>
<%@ page import="java.text.NumberFormat" %>
<%@ page import="java.text.SimpleDateFormat" %>
<%@ page import="java.util.ArrayList" %>
<%@ page import="java.util.List" %>
<%--
 Created by IntelliJ IDEA.
 User: marcus.achiume
 Date: Aug 21, 2012
 Time: 3:00:33 PM
 To change this template use File | Settings | File Templates.
--%>
<util:noCache/>
<%

    User currentUser = (User) session.getAttribute(User.SessionAttributeName);
    Service selectService = (Service) session.getAttribute(Service.class.getName());


    AgroFinResource agroFinResource = ConsoleApplicationCore.getInstance().getAgroFinResource();
    FinancialProductResource financialProductResource = ConsoleApplicationCore.getInstance().getFinancialProductResource();
    ServicesType servicesType = ServicesType.resolve(request.getParameter("servicesType"));
    Long serviceProviderId = Long.valueOf(request.getParameter("serviceProvider"));
    System.out.println("servicesType ==> " + servicesType.getType());
    System.out.println("serviceProviderId ==> " + serviceProviderId);
    //now we have the agent clients, now get their products
    // set content type and xml tag
    response.addHeader("Expires", "-1");
    response.addHeader("Pragma", "no-cache");
    response.setContentType("text/xml");

    // define variables from incoming columnValuesArray
    String posStart = "";
    if (request.getParameter("posStart") != null) {
        posStart = request.getParameter("posStart");
    } else {
        posStart = "0";
    }

    String count = "";
    if (request.getParameter("count") != null) {
        count = request.getParameter("count");
    } else {
        count = "80";
    }

    try {
        List<FinancialProduct> financialProducts = new ArrayList<FinancialProduct>();
        List<Contract> serviceContracts = ConsoleApplicationCore.getInstance().getContractResource().getAllServiceContracts(selectService.getAgroServiceId()).getPayload().getValues();
        for (Contract serviceContract : serviceContracts) {
            System.out.println("serviceContract.toXML() ===>" + serviceContract.toXML());
            //get the contract products
            if (com.ads.agropay.persistence.views.enums.ServicesType.resolve(serviceContract.getContractType()) == ServicesType.AGENCY) {
                financialProducts.addAll(serviceContract.getFinancialProducts());
            }
        }
        /*if(servicesType==ServicesType.AGENCY){
            List<FinancialProductAgency> financialProductAgencies = financialProductResource.getAllAgentProducts(serviceProviderId).getPayload().getValues();
            for (FinancialProductAgency financialProductAgency : financialProductAgencies) {
                financialProducts.add(financialProductAgency.getFinancialProduct());
                if(financialProductAgency.isActive()) {
                    crossReferenceTable.put(financialProductAgency.getFinancialProduct().getProductId(), financialProductAgency);
                }
            }

        } else{
            financialProducts = financialProductResource.getAllProductsForOrganization(serviceProviderId).getPayload().getValues();
        }
*/
        Integer totalCount = 0;
        //now these products may require agent linking, if not already linked


        totalCount = financialProducts.size();
        // if this is the first query - get total number of records in the query result
        // Execute the query
        boolean state;
        Long agroFinProductId, repayments, repaymentFrequency;
        String accountNumber, productName, bankName, shortName, amortization, frequency;
        Float annualInterestRate = null;
        FinancialProductType productType;
        SimpleDateFormat sdf = new SimpleDateFormat("dd MMM, yyyy HH:mm");
        Timestamp creationDate;

        NumberFormat numberFormat = new DecimalFormat("###,##0.##");
        String contextPath = application.getContextPath();
        String img = null;
        out.println("<rows total_count='" + totalCount + "' pos='" + posStart + "'>");
        for (FinancialProduct financialProduct : financialProducts) {
            agroFinProductId = financialProduct.getAgroFinProductId();
            LoanProduct loanProduct = agroFinResource.getLoanProductById(agroFinProductId.toString()).getPayload();
            productName = loanProduct.getName();
            productType = financialProduct.getFinancialProductType();
            shortName = loanProduct.getShortName();
            bankName = financialProduct.getProvider().getOrganizationName();
            annualInterestRate = loanProduct.getAnnualInterestRate();
            amortization = loanProduct.getAmortizationType().getValue();
            repayments = loanProduct.getNumberOfRepayments();
            frequency = loanProduct.getRepaymentFrequencyType().getValue();
            repaymentFrequency = loanProduct.getRepaymentEvery();
            state = financialProduct.isActive();
            if (state) {
                img = contextPath + "/dhtmlx/datagrid/codebase/imgs/green.gif";
            } else {
                img = contextPath + "/dhtmlx/datagrid/codebase/imgs/red.gif";
            }

            out.println("<row id='" + financialProduct.getProductId() + "'>");

            out.println("<cell>");
            out.println(img);
            out.println("</cell>");


            out.println("<cell>");
            out.println(productName);
            out.println("</cell>");

            out.println("<cell>");
            out.println(shortName);
            out.println("</cell>");

            out.println("<cell>");
            out.println(bankName);
            out.println("</cell>");

            out.println("<cell>");
            out.println(productType.getReadableValue());
            out.println("</cell>");

            out.println("<cell>");
            out.println(annualInterestRate);
            out.println("</cell>");

            out.println("<cell>");
            out.println(amortization);
            out.println("</cell>");


            out.println("<cell>");
            out.println(repayments + " repayments");
            out.println("</cell>");


            out.println("<cell>");
            out.println("Every " + repaymentFrequency + " " + frequency);
            out.println("</cell>");
            out.println("</row>");
        }

        out.write("</rows>");
    } catch (Exception ex) {
        ex.printStackTrace();
    }


%>