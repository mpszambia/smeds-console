<%@ taglib prefix="util" uri="mps-util" %>
<%@ page import="com.ads.agropay.console.services.ConsoleApplicationCore" %>
<%@ page import="com.ads.agropay.persistence.security.views.User" %>
<%@ page import="com.ads.agropay.persistence.views.FinancialProduct" %>
<%@ page import="com.ads.agropay.persistence.views.enums.FinancialProductType" %>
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

        List<FinancialProduct> financialProducts = null;
        if (ConsoleApplicationCore.getInstance().getFinancialProductResource().getAllProducts() != null
            && ConsoleApplicationCore.getInstance().getFinancialProductResource().getAllProducts().getPayload() != null) {
            financialProducts = ConsoleApplicationCore.getInstance().getFinancialProductResource().getAllProducts().getPayload().getValues();
        }

        if (financialProducts == null) {
            out.println("<rows total_count='0' pos='" + posStart + "'>");
            out.write("</rows>");
            return;
        }

        totalCount = financialProducts.size();
        // if this is the first query - get total number of records in the query result
             // Execute the query
        boolean state;
        Long agroFinProductId;
        Integer repayments;
        String accountNumber, productName,bankName,shortName,amortization,frequency;
        Float annualInterestRate = null;
        FinancialProductType productType;
        SimpleDateFormat sdf = new SimpleDateFormat("dd MMM, yyyy HH:mm");
        Timestamp creationDate;

        NumberFormat numberFormat = new DecimalFormat("###,##0.##");
        String contextPath = application.getContextPath();
        String img = null;
        out.println("<rows total_count='" + totalCount + "' pos='" + posStart + "'>");
        for (FinancialProduct financialProduct : financialProducts) {
            if (financialProduct == null) continue;

            productName = financialProduct.getProductName();
            productType = financialProduct.getFinancialProductType();
            shortName = financialProduct.getProductShortName();
            bankName = (financialProduct.getProvider() != null) ? financialProduct.getProvider().getOrganizationName() : "N/A";
            annualInterestRate = (financialProduct.getInterestRate() != null) ? financialProduct.getInterestRate().floatValue() : 0.0f;
            repayments = financialProduct.getNumberOfPayments();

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
            out.println(repayments+" repayments");
            out.println("</cell>");


            out.println("</row>");
        }

        out.write("</rows>");
    }
    catch (Exception ex) {
        ex.printStackTrace();
    }


%>