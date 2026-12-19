<%@ page import="com.ads.agropay.console.services.ConsoleApplicationCore" %>
<%@ page import="com.ads.agropay.persistence.rest.resources.BeneficiaryCardResource" %>
<%@ page import="com.ads.agropay.persistence.security.views.User" %>
<%@ page contentType="text/html" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<%@ taglib prefix="sql" uri="http://java.sun.com/jsp/jstl/sql" %>
<%@ taglib prefix="util" uri="mps-util" %>

<util:noCache/>
<%
    String output = "0|";
    try {
        User currentUser = (User) session.getAttribute(User.SessionAttributeName);
        BeneficiaryCardResource beneficiaryCardResource = ConsoleApplicationCore.getInstance().getBeneficiaryCardResource();
        Boolean validity = Boolean.valueOf(request.getParameter("validity"));
        Boolean all = Boolean.valueOf(request.getParameter("all"));
        if(all){
            Long beneficiaryId = Long.valueOf(request.getParameter("beneficiaryId"));
            beneficiaryCardResource.updateBeneficiaryCardsValidity(beneficiaryId,validity);
        }else{
            Long cardId = Long.valueOf(request.getParameter("cardId"));
            beneficiaryCardResource.updateCardValidity(cardId,validity);
        }

    } catch (Exception ex) {
        ex.printStackTrace();
        output = "-1|"+ex.getMessage();
    }
    out.print(output);
%>
