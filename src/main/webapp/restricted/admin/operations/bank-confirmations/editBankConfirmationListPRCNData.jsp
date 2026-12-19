<%@ page import="com.ads.agropay.console.services.ConsoleApplicationCore" %>
<%@ page import="com.ads.agropay.console.tags.util.StringCaseTag" %>
<%@ page import="com.ads.agropay.persistence.rest.resources.ProduceReceiptResource" %>
<%@ page import="com.ads.agropay.persistence.views.Beneficiary" %>
<%@ page import="com.ads.agropay.persistence.views.DataTransferList" %>
<%@ page import="com.ads.agropay.persistence.views.ProduceReceipt" %>
<%@ page import="com.ads.agropay.persistence.views.RestResponse" %>
<%@ page import="java.text.DecimalFormat" %>
<%@ page import="java.text.NumberFormat" %>
<%@ page import="java.text.SimpleDateFormat" %>
<%@ page import="java.util.List" %>
<%--
 Created by IntelliJ IDEA.
 User: marcus.achiume
 Date: Oct 1, 2012
 Time: 3:19:59 PM
 To change this template use File | Settings | File Templates.
--%>
<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<%@ taglib prefix="util" uri="mps-util" %>

<util:noCache/>

<%

    // set content type and xml tag
    response.addHeader("Expires","-1");
    response.addHeader("Pragma","no-cache");
    response.setContentType("text/xml");

    Long bclId = Long.valueOf(request.getParameter("bclId"));
    System.out.println("bclId = " + bclId);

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
        count = "100";
    }
    String totalCount = "";
    try {

        ProduceReceiptResource produceReceiptResource = ConsoleApplicationCore.getInstance().getProduceReceiptResource();

        RestResponse<DataTransferList<ProduceReceipt>> restResponse = produceReceiptResource.getBCLPrcns(bclId);
        List<ProduceReceipt> produceReceiptList = restResponse.getPayload().getValues();
        if(restResponse.isSuccess()){
            produceReceiptList = restResponse.getPayload().getValues();
        }

        String searchValue = request.getParameter("searchValue");
        searchValue = (searchValue != null) ? searchValue.trim() : "";
        // if this is the first query - get total number of records in the query result
        if (posStart.equals("0")) {
            totalCount = String.valueOf(produceReceiptList.size());
        } else {
            totalCount = "";
        }
        SimpleDateFormat sdf = new SimpleDateFormat("dd/MM/yy HH:mm:ss");
        NumberFormat numberFormat = new DecimalFormat("###,##0.##");
        out.println("<rows total_count='" + totalCount + "' pos='" + posStart + "'>");
        Long rowId = null;
        Beneficiary beneficiary = null;
        for (ProduceReceipt produceReceipt : produceReceiptList) {
            rowId = produceReceipt.getPrcnId();
            beneficiary = produceReceipt.getIssuedTo();
            out.println("<row id='" + rowId + "'>");
            out.println("<cell>");
            out.println(produceReceipt.getPrcnNumber());
            out.println("</cell>");
            out.println("<cell>");
            out.println(sdf.format(produceReceipt.getCreationTime()));
            out.println("</cell>");
            out.println("<cell>");
            out.println(StringCaseTag.title(beneficiary.names()));
            out.println("</cell>");
            out.println("<cell>");
            out.println(beneficiary.getActiveMobileNumber());
            out.println("</cell>");
            out.println("<cell>");
            out.println(numberFormat.format(produceReceipt.getCropValue()));
            out.println("</cell>");
            out.println("<cell>");
            out.println(StringCaseTag.title(produceReceipt.getIssuedFrom().getTownName()));
            out.println("</cell>");
            out.println("</row>");
        }

        out.write("</rows>");
    }
    catch (Exception ex) {
        ex.printStackTrace();
    }


%>