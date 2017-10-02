<%@ taglib prefix="util" uri="mps-util" %>
<%@ page import="com.ads.agropay.agrofin.connector.core.dto.loans.LoanAccount" %>
<%@ page import="com.ads.agropay.agrofin.connector.core.util.io.DateHelper" %>
<%@ page import="com.ads.agropay.console.services.ConsoleApplicationCore" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<%@ page import="com.ads.agropay.console.services.DatabaseConnector" %>
<%@ page import="com.ads.agropay.console.tags.util.StringCaseTag" %>
<%@ page import="com.ads.agropay.persistence.rest.resources.AgroFinResource" %>
<%@ page import="com.ads.agropay.persistence.security.views.User" %>
<%@ page import="org.hibernate.Session" %>
<%@ page import="java.sql.Connection" %>
<%@ page import="java.sql.ResultSet" %>
<%@ page import="java.sql.SQLException" %>
<%@ page import="java.sql.Statement" %>
<%@ page import="java.text.DecimalFormat" %>
<%@ page import="java.text.NumberFormat" %>
<%@ page import="java.text.SimpleDateFormat" %>
<%@ page import="java.util.Date" %>
<%--
 Created by IntelliJ IDEA.
 User: marcus.achiume
 Date: Aug 21, 2012
 Time: 4:22:30 PM
 To change this template use File | Settings | File Templates.
--%>
<util:noCache/>
<%

    // set content type and xml tag
    response.addHeader("Expires", "-1");
    response.addHeader("Pragma","no-cache");
    response.setContentType("text/xml");

    Session hbmSession = null;
    Connection connection = null;
    Statement statement = null;
    ResultSet resultSet = null;
    SimpleDateFormat sdf = new SimpleDateFormat("dd MMM, yyyy");


    // define variables from incoming columnValuesArray
    String posStart = "";
    String productId =request.getParameter("productId");

    String productType = request.getParameter("productType");
    if (request.getParameter("posStart") != null) {
        posStart = request.getParameter("posStart");
    } else {
        posStart = "0";
    }

    String count = "";
    if (request.getParameter("count") != null) {
        count = request.getParameter("count");
    } else {
        count = "50";
    }

    try {

        LoanAccount loanAccount = null;
        AgroFinResource agroFinResource = ConsoleApplicationCore.getInstance().getAgroFinResource();
        User currentUser = (User) session.getAttribute(User.SessionAttributeName);

        final String contextPath = application.getContextPath();

        connection = DatabaseConnector.getConnection();
        statement = connection.createStatement();
        String productLoansQuery = " SELECT b.beneficiaryId,b.firstName, b.lastName,b.nrc,b.gender, fp.type, scl.agrofinLoanId, scl.active " +
                " FROM scheme_loan_register scl " +
                " LEFT JOIN beneficiaries b ON b.beneficiaryId = scl.subscriberId " +
                " LEFT JOIN financial_products fp ON fp.productId = scl.financialProductId " +
                " WHERE scl.financialProductId = " +productId+
                " AND fp.type = '"+productType+"'";
        String searchValue = request.getParameter("searchValue");
        searchValue = (searchValue != null) ? searchValue.trim() : "";

        //productLoansQuery += " AND (b.firstName LIKE '%" + searchValue + "%'  OR b.lastName LIKE '%" + searchValue + "%' OR bmn.phoneNumber LIKE '%" + searchValue + "%' OR b.NRC LIKE '%" + searchValue + "%' ) ";

        // if this is the first query - get total number of records in the query result
        String totalCount = "";
        if (posStart.equals("0")) {
            String sqlCount = "SELECT COUNT(*) AS cnt FROM (" + productLoansQuery + ") AS tbl ";
            resultSet = statement.executeQuery(sqlCount);
            resultSet.next();
            totalCount = resultSet.getString("cnt");
            resultSet.close();
        } else {
            totalCount = "";
        }

        productLoansQuery += " LIMIT " + posStart + "," + count;
        // Execute the query
        resultSet = statement.executeQuery(productLoansQuery);

        NumberFormat nf = new DecimalFormat("###,##0");
        NumberFormat numberFormat = new DecimalFormat("###,##0.##");

        long beneficiaryId, agrofinLoanId;
        int state, paymentState, daysWorked;
        double unitCost, loanAmount;
        boolean active = false;
        String firstName,lastName, purpose,productName, loanAccountNumber, nrc,  gender,img;
        Date applicationDate = null;
        String status = null;
        out.println("<rows total_count='" + totalCount + "' pos='" + posStart + "'>");

        Boolean npa = false;
        while (resultSet.next()) {

            beneficiaryId = resultSet.getLong("b.beneficiaryId");
            agrofinLoanId = resultSet.getLong("scl.agrofinLoanId");
            loanAccount = agroFinResource.getLoanById(agrofinLoanId).getPayload();
            firstName = resultSet.getString("b.firstName");
            lastName = resultSet.getString("b.lastName");
            nrc = resultSet.getString("b.nrc");

            gender = resultSet.getString("b.gender");
            active = loanAccount.isActive();
            purpose = loanAccount.getLoanPurposeName();
            productName = loanAccount.getLoanProductName();
            applicationDate = DateHelper.toDate(loanAccount.getTimeline().getSubmittedOnDate());
            status = loanAccount.getStatus().getCode();
            if(loanAccount.getStatus().getPendingApproval()){
                status = "Pending Approval";
            }else if(loanAccount.getStatus().getWaitingForDisbursal()){
                status = "Pending Disbursal";
            }else if(loanAccount.getStatus().getActive()){
                status = "Active";
            }  else if(loanAccount.getStatus().getClosed()){
                status = "Closed";
            }
            loanAccountNumber = loanAccount.getAccountNo();
            if (active) {
                img = contextPath + "/dhtmlx/datagrid/codebase/imgs/green.gif";
            } else {
                img = contextPath + "/dhtmlx/datagrid/codebase/imgs/red.gif";
            }

            lastName = (lastName != null) ? StringCaseTag.title(lastName) : "";
            nrc = (nrc != null) ? nrc : "";
            out.println("<row id='" + beneficiaryId + "'>");
            out.println("<cell>");
            out.println(img);
            out.println("</cell>");


            out.println("<cell>");
            out.println(firstName+" "+lastName);
            out.println("</cell>");

            out.println("<cell>");
            out.println(nrc);
            out.println("</cell>");

            out.println("<cell>");
            out.println(gender);
            out.println("</cell>");

            out.println("<cell>");
            out.println(loanAccountNumber);
            out.println("</cell>");

            out.println("<cell>");
            out.println(loanAccount.getCurrency().getDisplaySymbol()+numberFormat.format(loanAccount.getPrincipal()));
            out.println("</cell>");

            out.println("<cell>");
            out.println(purpose);
            out.println("</cell>");

            out.println("<cell>");
            out.println(sdf.format(applicationDate));
            out.println("</cell>");

            out.println("<cell>");
            out.println(status);
            out.println("</cell>");


            out.println("</row>");
        }

        out.write("</rows>");
    }
    catch (Exception ex) {
        ex.printStackTrace();
    }
    finally {

        try {
            if (resultSet != null)
                resultSet.close();
            if (statement != null)
                statement.close();
            if (connection != null)
                connection.close();
            if (hbmSession != null)
                hbmSession.close();
        } catch (SQLException sqe) {
            sqe.printStackTrace();
        }
    }

%>