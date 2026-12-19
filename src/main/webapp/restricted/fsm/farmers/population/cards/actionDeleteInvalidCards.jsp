<%@ page import="com.ads.agropay.console.services.ConsoleApplicationCore" %>
<%@ page import="com.ads.agropay.persistence.rest.resources.BeneficiaryCardResource" %>
<%@ page contentType="text/html" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<%@ taglib prefix="sql" uri="http://java.sun.com/jsp/jstl/sql" %>
<%@ taglib prefix="util" uri="mps-util" %>

<util:noCache/>
<%
    String output = "0|";
    String message = "";
    try {
        BeneficiaryCardResource beneficiaryCardResource = ConsoleApplicationCore.getInstance().getBeneficiaryCardResource();
        Long beneficiaryId = Long.valueOf(request.getParameter("beneficiaryId"));
        output = output+beneficiaryCardResource.deleteInvalidCards(beneficiaryId).getMessage();

    } catch (Exception ex) {
        ex.printStackTrace();
        output = "-1|"+ex.getMessage();
    }
    out.print(output);
%>
