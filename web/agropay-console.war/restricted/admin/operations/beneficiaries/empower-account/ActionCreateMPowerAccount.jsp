<%--
  Created by IntelliJ IDEA.
  User: marcus.achiume
  Date: Aug 16, 2010
  Time: 10:52:25 AM
  To change this template use File | Settings | File Templates.
--%>
<%@ page import="com.ads.agropay.console.services.ConsoleApplicationCore" %>
<%@ page import="com.ads.agropay.persistence.rest.resources.BeneficiaryResource" %>
<%@ page import="com.ads.agropay.persistence.views.RestResponse" %>
<%@ page import="com.ads.agropay.persistence.views.enums.TransactionPlatform" %>
<%@ page contentType="text/html" %>
<%

    String html = "0|";
    try {
        Long beneficiaryId = Long.valueOf(request.getParameter("beneficiaryId"));
        BeneficiaryResource beneficiaryResource = ConsoleApplicationCore.getInstance().getBeneficiaryResource();
        RestResponse<Long> restResponse = beneficiaryResource.registerBankAccount(beneficiaryId, TransactionPlatform.AGROPAY.getType());
        System.out.println("restResponse.toXML() ==> " + restResponse.toXML());
        if (restResponse.isSuccess()) {
            html = html + restResponse.getMessage();
        } else {
            html = "1|" + restResponse.getMessage();
        }
    } catch (Exception ex) {
        ex.printStackTrace();
        html = "-1|" + ex.getMessage();
    } finally {
        out.write(html);
    }

%>
