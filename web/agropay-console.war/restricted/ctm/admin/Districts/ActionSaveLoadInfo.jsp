<%@ page import="com.ads.agropay.console.services.ConsoleApplicationCore" %>
<%@ page import="com.ads.lafarge.qms.persistence.views.Load" %>
<%@ page contentType="text/html" %>

<%@ page contentType="text/html" %>
<%
    try {


        String loadNumber = request.getParameter("loadNumber");
        String id = request.getParameter("id");

        Load load = ConsoleApplicationCore.getInstance().getLoadResource().getLoadById(id).getPayload();
        loadNumber = loadNumber.trim();
        load.setLoadNumber(loadNumber);
        ConsoleApplicationCore.getInstance().getLoadResource().update(load);


    } catch (Exception ex) {
        ex.printStackTrace();
    }

%>
