<%@ taglib prefix="util" uri="mps-util" %>
<%@ page import="com.ads.agropay.console.services.ConsoleApplicationCore" %>
<%@ page import="com.ads.agropay.persistence.rest.resources.AgroFinResource" %>
<%@ page import="com.ads.agropay.persistence.security.views.User" %>
<%@ page import="com.ads.agropay.persistence.views.FinancialProduct" %>
<%@ page import="com.ads.agropay.persistence.views.enums.FinancialProductType" %>
<%@ page import="com.mps.fis.core.dto.products.LoanProduct" %>
<%@ page import="java.sql.Timestamp" %>
<%@ page import="java.text.DecimalFormat" %>
<%@ page import="java.text.NumberFormat" %>
<%@ page import="java.text.SimpleDateFormat" %>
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

    AgroFinResource agroFinResource = ConsoleApplicationCore.getInstance().getAgroFinResource();
    String serviceProviderId = request.getParameter("serviceProvider");

    // set content type and xml tag
    response.addHeader("Expires", "-1");
    response.addHeader("Pragma","no-cache");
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



        Integer totalCount = 0;

        List<FinancialProduct> financialProducts = ConsoleApplicationCore.getInstance().getFinancialProductResource().getAllProductsForOrganization(Long.valueOf(serviceProviderId)).getPayload().getValues();
        totalCount = financialProducts.size();
        // if this is the first query - get total number of records in the query result
        // Execute the query
        boolean state;
        Long agroFinProductId,repayments,repaymentFrequency;
        String accountNumber, productName,bankName,shortName,amortization,frequency;
        Float annualInterestRate = null;
        FinancialProductType productType;
        SimpleDateFormat sdf = new SimpleDateFormat("dd MMM, yyyy HH:mm");
        Timestamp creationDate;

        NumberFormat numberFormat = new DecimalFormat("###,##0.##");
        String contextPath = application.getContextPath();
        String img = null;
        int checked = 0;
        out.println("<rows total_count='" + totalCount + "' pos='" + posStart + "'>");
        for (FinancialProduct financialProduct : financialProducts) {
            checked = financialProduct.inCatalog()?1:0;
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
            out.println(repayments+" repayments");
            out.println("</cell>");


            out.println("<cell>");
            out.println("Every "+repaymentFrequency+" "+frequency);
            out.println("</cell>");

            out.println("<cell>"+checked+"</cell>");

            out.println("</row>");
        }

        out.write("</rows>");
    }
    catch (Exception ex) {
        ex.printStackTrace();
    }


%>