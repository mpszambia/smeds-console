<%@ page import="com.ads.agropay.console.services.ConsoleApplicationCore" %>
<%@ page import="com.ads.agropay.persistence.security.views.User" %>
<%@ page import="com.ads.agropay.persistence.views.RestResponse" %>
<%@ page import="com.ads.agropay.persistence.views.Scheme" %>
<%@ page import="com.ads.agropay.persistence.views.SchemeCredit" %>
<%@ page contentType="text/html" %>

<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<%@ taglib prefix="sql" uri="http://java.sun.com/jsp/jstl/sql" %>
<%@ taglib prefix="util" uri="mps-util" %>
<util:noCache/>
<%

    String output = "-4|Unknown error.";

    try {

        User user = (User) session.getAttribute(User.SessionAttributeName);
        Scheme scheme  = (Scheme) session.getAttribute(Scheme.class.getName());
        Long productId = Long.valueOf(request.getParameter("productId"));
        Long contractId = Long.valueOf(request.getParameter("contractId"));
        Boolean autoSubscribe = Boolean.valueOf(request.getParameter("autoSubscribe"));
        Double schemeRate = Double.valueOf(request.getParameter("schemeRate"));

        SchemeCredit schemeCredit = new SchemeCredit();
        schemeCredit.setFinancialProductId(productId);
        schemeCredit.setSchemeId(scheme.getSchemeId());
        schemeCredit.setContractId(contractId);
        schemeCredit.setSchemeInterestRate(schemeRate);
        schemeCredit.setAutoSubscribe(autoSubscribe);
        schemeCredit.setCreatedBy(user.getCreatedBy());

        RestResponse<Long> restResponse =  ConsoleApplicationCore.getInstance().getSchemeResource().registerSchemeCredit(schemeCredit);
        if(restResponse.isSuccess()){
                output = "0|"+restResponse.getMessage();
        }else{
            output = "-1|"+restResponse.getMessage();
        }

    } catch (Exception ex) {
        ex.printStackTrace();
        output = "-4|Update failed. "+ex.getMessage();
    }
    out.print(output);

%>

