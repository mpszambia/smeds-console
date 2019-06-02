<%@ page import="com.ads.agropay.console.services.ConsoleApplicationCore" %>
<%@ page import="com.ads.agropay.persistence.security.views.User" %>
<%@ page import="com.ads.agropay.persistence.views.RestResponse" %>
<%@ page import="com.ads.agropay.persistence.views.enums.DepositStatus" %>
<%@ page contentType="text/html" %>

<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<%@ taglib prefix="sql" uri="http://java.sun.com/jsp/jstl/sql" %>
<%@ taglib prefix="util" uri="mps-util" %>
<util:noCache/>
<%

    String output = "-4|Unknown error.";

    try {

        User user = (User) session.getAttribute(User.SessionAttributeName);
        Long contributionId = Long.valueOf(request.getParameter("contributionId"));
        Boolean state = Boolean.valueOf(request.getParameter("state"));
        Boolean accepted = Boolean.valueOf(request.getParameter("accepted"));
        DepositStatus depositStatus = null;
        if(state){
            if(accepted) {
                depositStatus = DepositStatus.EFT_TRANSFER_REQUESTED;
            }else{
                depositStatus = DepositStatus.DEPOSIT_CONFIRMED;
            }
            RestResponse<Boolean> restResponse =  ConsoleApplicationCore.getInstance().getSchemeResource().updateSchemeContributionStatus(contributionId,depositStatus.getStatus());
            if(restResponse.isSuccess()){
                output = "0|"+restResponse.getMessage();
            }else{
                output = "-1|"+restResponse.getMessage();
            }

        }
    } catch (Exception ex) {
        ex.printStackTrace();
        output = "-4|Update failed. "+ex.getMessage();
    }
    out.print(output);

%>

