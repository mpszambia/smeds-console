<%@ page import="com.ads.agropay.console.services.ConsoleApplicationCore" %>
<%@ page import="com.ads.agropay.persistence.rest.resources.BusinessResource" %>
<%@ page import="com.ads.agropay.persistence.views.RestResponse" %>
<%@ page contentType="text/html" %>
<%

    String html = "0|";
    String message = "";
    try {
        BusinessResource businessResource = ConsoleApplicationCore.getInstance().getBusinessResource();
        Long contractId = Long.valueOf(request.getParameter("contractId"));
        RestResponse<Long> restResponse = businessResource.deRegisterContract(contractId);
        if (restResponse.isSuccess()) {
            message = restResponse.getMessage();

        }
        html = html + message;
    } catch (Exception ex) {
        ex.printStackTrace();
        html = "-1|" + ex.getMessage();
    } finally {
        out.write(html);
    }

%>
