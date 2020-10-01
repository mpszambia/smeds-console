<%@ page import="com.ads.agropay.console.services.ConsoleApplicationCore" %>
<%@ page import="com.ads.agropay.persistence.views.Beneficiary" %>
<%--
  Created by IntelliJ IDEA.
  User: marcus.achiume
  Date: Aug 16, 2010
  Time: 10:52:25 AM
  To change this template use File | Settings | File Templates.
--%>
<%--<%@ page contentType="application/xml" %>--%>
<%
    String beneficiaryNrc = request.getParameter("nrc");
    //String beneficiaryNrc = nrc.replaceAll("-", "/");

    Beneficiary beneficiary = new Beneficiary();
    try {
        if (beneficiaryNrc != null) {
            beneficiaryNrc = beneficiaryNrc.trim();
            beneficiary = ConsoleApplicationCore.getInstance().getBeneficiaryResource().getFarmerByNrc(beneficiaryNrc).getPayload();

            if (beneficiary == null || !beneficiary.objectValid()) {
                beneficiary = new Beneficiary();
            }
        } else {
            beneficiary = new Beneficiary();
        }
    } catch (Throwable exception) {
        System.out.println("exception = " + exception.getMessage());
        beneficiary = new Beneficiary();
    } finally {
        if (beneficiary != null) {
            String data = beneficiary.toString();
            out.write(data);
        }

    }

%>