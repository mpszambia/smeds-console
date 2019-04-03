<%@ page import="com.ads.agropay.console.services.ConsoleApplicationCore" %>
<%@ page import="com.ads.agropay.persistence.views.RestResponse" %>
<%@ page import="com.ads.agropay.persistence.views.TransferRequest" %>
<%@ page contentType="text/html" %>
<%

    Long requestId = Long.valueOf(request.getParameter("requestId"));
    try {
        RestResponse<TransferRequest> restResponse = ConsoleApplicationCore.getInstance().getBusinessResource().authorizeTransfer(requestId);
    } catch (Exception ex) {
        ex.printStackTrace();
    } finally {
        out.write(requestId.toString());
    }

%>
