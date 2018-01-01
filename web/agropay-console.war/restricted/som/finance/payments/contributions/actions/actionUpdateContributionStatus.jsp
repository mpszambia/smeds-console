<%@ page import="com.ads.agropay.console.services.ConsoleApplicationCore" %>
<%@ page import="com.ads.agropay.persistence.rest.resources.SchemeResource" %>
<%@ page import="com.ads.agropay.persistence.security.views.User" %>
<%@ page import="com.ads.agropay.persistence.views.RestResponse" %>
<%@ page import="com.ads.agropay.persistence.views.SchemeLoanContribution" %>
<%@ page import="com.ads.agropay.persistence.views.enums.DepositStatus" %>
<%@ taglib prefix="util" uri="mps-util" %>
<%--
 Created by IntelliJ IDEA.
 User: marcus.achiume
 Date: Aug 24, 2012
 Time: 5:57:40 PM
 To change this template use File | Settings | File Templates.
--%>
<util:noCache/>

<%

    String output = "";

    try {
        DepositStatus depositStatus = null;
        DepositStatus nextStage = null;
        User currentUser = (User) session.getAttribute(User.SessionAttributeName);
        SchemeResource schemeResource = ConsoleApplicationCore.getInstance().getSchemeResource();
        long contributionId = Long.valueOf(request.getParameter("contributionId"));
        Boolean forward = Boolean.valueOf (request.getParameter("forward"));
        RestResponse<SchemeLoanContribution> restResponse = schemeResource.getSchemeContribution(contributionId);
        RestResponse<Boolean> booleanResponse = null;
        if(restResponse.isSuccess()) {
            SchemeLoanContribution schemeLoanContribution = restResponse.getPayload();
            //now we move the contribution into which state?
            depositStatus = schemeLoanContribution.getDepositStatus();
            if(forward) {
                nextStage = DepositStatus.next(depositStatus);
            }else {
                nextStage = DepositStatus.previous(depositStatus);
            }
                schemeLoanContribution.setDepositStatus(nextStage);
                booleanResponse = schemeResource.updateSchemeContributionStatus(contributionId,nextStage.getStatus());
                if(booleanResponse.isSuccess()) {
                    boolean success = booleanResponse.getPayload();
                    if(success) {
                        output = "0|Contribution status updated to " + nextStage.getStatus() + ".";
                    }else{
                        output = "-1|Failed to update Contribution status to " + nextStage.getStatus() + ".";
                    }
                }else{
                    output = "-1|Failed to update Contribution status to " + nextStage.getStatus() + ".";
                }
            }
        else{
            output = "4|"+restResponse.getMessage();
        }

    } catch (Exception ex) {
        output = "-4|Internal server error.";
        ex.printStackTrace();
    }

    out.print(output);

%>