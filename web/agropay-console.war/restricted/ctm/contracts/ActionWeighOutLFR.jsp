<%@ page import="com.ads.agropay.console.services.ConsoleApplicationCore" %>
<%@ page contentType="text/html" %>
<%

    String html = "";
    try {
        String lfrId = request.getParameter("lfrId");
        String createdBy = request.getParameter("createdBy");
        Boolean loadFulfilled = Boolean.valueOf(request.getParameter("loadFulfilled"));
        ConsoleApplicationCore.getInstance().getBusinessOperationsResource().weighOutLFR(lfrId,loadFulfilled, createdBy);
    } catch (Throwable ex) {
        ex.printStackTrace();
    } finally{
        out.write(html);
    }

%>
