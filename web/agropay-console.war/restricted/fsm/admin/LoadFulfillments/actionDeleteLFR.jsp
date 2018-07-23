<%@ page import="com.ads.agropay.console.services.ConsoleApplicationCore" %>
<%@ page contentType="text/html" %>
<%

    Long lfrId = Long.valueOf(request.getParameter("lfrId"));
    try {
        lfrId = ConsoleApplicationCore.getInstance().getBusinessOperationsResource().rollBackLFRLifecycle(lfrId).getPayload().getLfrId();
    } catch (Exception ex) {
        ex.printStackTrace();
    } finally {
        out.write(lfrId.toString());
    }

%>
