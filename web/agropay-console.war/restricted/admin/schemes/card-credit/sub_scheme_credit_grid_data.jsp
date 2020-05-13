<%--
  Created by IntelliJ IDEA.
  User: marcus.achiume
  Date: Jul 20, 2010
  Time: 1:01:41 PM
  To change this template use File | Settings | File Templates.
--%>

<%@ page import="com.ads.agropay.console.services.ConsoleApplicationCore" %>
<%@ page import="com.ads.agropay.persistence.rest.resources.SchemeResource" %>
<%@ page import="com.ads.agropay.persistence.views.DataTransferList" %>
<%@ page import="com.ads.agropay.persistence.views.RestResponse" %>
<%@ page import="com.ads.agropay.persistence.views.Scheme" %>
<%@ page import="com.ads.agropay.persistence.views.SchemeFundsDisbursement" %>
<%@ page import="com.mps.util.CurrencyFormatter" %>
<%@ page import="java.text.SimpleDateFormat" %>
<%@ page import="java.util.ArrayList" %>
<%@ page import="java.util.List" %>


<%
    // set content type and xml tag
    // set content type and xml tag
    response.addHeader("Expires","-1");
    response.addHeader("Pragma","no-cache");
    response.setContentType("text/xml");

    Scheme scheme = (Scheme) session.getAttribute(Scheme.class.getName());

    String schemeName = scheme.getSchemeName();
    Long schemeId = scheme.getSchemeId();
    Long farmerCount = scheme.getSchemeFarmerCount();
    Double schemeValue = scheme.getCreditAmount();
    List<SchemeFundsDisbursement> schemeFundsDisbursementList = new ArrayList<>();
    SchemeResource schemeResource = ConsoleApplicationCore.getInstance().getSchemeResource();
    RestResponse<DataTransferList<SchemeFundsDisbursement>> restResponse = schemeResource.getSchemeFundsDisbursements(schemeId);
    if(restResponse.isSuccess()){
        DataTransferList<SchemeFundsDisbursement> dataTransferList = restResponse.getPayload();
        schemeFundsDisbursementList = dataTransferList.getValues();
    }
    // define variables from incoming columnValuesArray
    String posStart = request.getParameter("posStart");
    if (posStart == null) {
        posStart = "0";
    }

    String count = request.getParameter("count");
    if (count == null) {
        count = "100";
    }
    try {
        SimpleDateFormat dateFormat = new SimpleDateFormat("dd MMM, YYYY");
              // if this is the first query - get total number of records in the query result

        long disbursementId = -1,contractId = -1;
        String disbursedTotalValue, interestRate="0",amount = "0",duration="0", disbursementStatus,organizationName;
        String contextPath = application.getContextPath();
        Boolean credited = null;
        String img = null;
        int checked = 0;
        double creditedAmount = 0;
        double schemeTotal = 0;
        double disbursementAmount = 0;
        out.println("<rows>");
        //while (resultSet.next()) {
        for (SchemeFundsDisbursement schemeFundsDisbursement : schemeFundsDisbursementList) {

            disbursementId = schemeFundsDisbursement.getDisbursementId();
            disbursementAmount = schemeFundsDisbursement.getAmount();
            creditedAmount = schemeFundsDisbursement.getTotalCredited();
            schemeTotal  = farmerCount * schemeValue;
            disbursedTotalValue = CurrencyFormatter.format(creditedAmount,true);
            credited = schemeFundsDisbursement.getCredited();
            amount =  CurrencyFormatter.format(disbursementAmount,true);
            if (credited) {
                img = contextPath + "/dhtmlx/datagrid/codebase/imgs/green.gif";
            } else {
                img = contextPath + "/dhtmlx/datagrid/codebase/imgs/red.gif";
            }
            if(creditedAmount < (disbursementAmount*farmerCount)) {
                checked = 0;
            }else{
                checked = 1;
            }
            out.println("<row id='" + disbursementId + "'>");
            out.println("<cell>");
            out.println(img);
            out.println("</cell>");
            out.println("<cell>");
            out.println(CurrencyFormatter.format(schemeValue,true));
            out.println("</cell>");
            out.println("<cell>");
            out.println(CurrencyFormatter.format(schemeTotal,true));
            out.println("</cell>");
            out.println("<cell>");
            out.println(amount);
            out.println("</cell>");
            out.println("<cell>");
            out.println(disbursedTotalValue);
            out.println("</cell>");
            out.println("<cell>");
            out.println(CurrencyFormatter.format(farmerCount));
            out.println("</cell>");
            out.println("<cell>"+checked+"</cell>");
            out.println("</row>");
        }

        out.write("</rows>");
    } catch (Exception ex) {
        ex.printStackTrace();
    }


%>
