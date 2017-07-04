<%@ page import="com.ads.agropay.console.services.ConsoleApplicationCore" %>
<%@ page import="com.ads.lafarge.qms.persistence.views.Load" %>
<%@ page import="com.ads.lafarge.qms.persistence.views.LoadStatus" %>
<%@ page import="com.ads.lafarge.qms.persistence.views.Order" %>
<%@ page import="java.sql.Timestamp" %>
<%@ page contentType="text/html" %>

<%@ page contentType="text/html" %>
<%
    try {

        String orderId = request.getParameter("orderId");
        String loadNumber = request.getParameter("loadNumber");
        String shipmentNumber = request.getParameter("shipmentNumber");
        String loadVolume = request.getParameter("loadVolume");
        String targetDispatchDate = request.getParameter("targetDispatchDate");
        String createdBy = request.getParameter("createdBy");

        Order order = ConsoleApplicationCore.getInstance().getOrderResource().getOrderById(orderId).getPayload();

        Load load = new Load();
        load.setLoadNumber(loadNumber);
        load.setLoadStatus(LoadStatus.PENDING);
        load.setOrder(order);
        load.setShipmentNumber(shipmentNumber);
        load.setLoadVolume(Long.parseLong(loadVolume));
        load.setTargetDispatchDate(new Timestamp(System.currentTimeMillis()));
        load.setCreatedBy(Long.parseLong(createdBy));

        ConsoleApplicationCore.getInstance().getLoadResource().create(load);

    } catch (Exception ex) {
        ex.printStackTrace();
    }

%>
