<%@ page import="com.ads.agropay.console.services.ConsoleApplicationCore" %>
<%@ page import="com.ads.agropay.persistence.views.Contract" %>
<%@ page import="com.ads.agropay.persistence.views.VirtualStockLevel" %>
<%@ page import="org.hibernate.Session" %>
<%@ page import="org.joda.time.DateTime" %>
<%@ page import="java.sql.Connection" %>
<%@ page import="java.sql.PreparedStatement" %>
<%@ page import="java.sql.ResultSet" %>
<%
    Long locationId = Long.valueOf(request.getParameter("locationId"));
    Long productId = Long.valueOf(request.getParameter("productId"));
    Long contractId = Long.valueOf(request.getParameter("contractId"));
    Contract contract = ConsoleApplicationCore.getInstance().getContractResource().getById(contractId).getPayload();
    int contractVolume = contract.getContractVolume();
    int deliveredVolume = contract.getDeliveredVolume();
    int soldVolume = 0;

    VirtualStockLevel virtualStockLevel =
            ConsoleApplicationCore.getInstance().getBusinessResource().getVirtualStockLevelForProductByLocationId(locationId, productId, com.ads.agropay.persistence.views.enums.ProductType.INPUT.getType()).getPayload();

    // set content type and xml tag
    response.addHeader("Expires", "-1");
    response.addHeader("Pragma", "no-cache");
    response.setContentType("text/xml");
    Connection connection = null;
    PreparedStatement statement = null;
    ResultSet rs = null;
    Session hbSession = null;
    double actualQty, incomingQty, outgoingQty, soldQty = 0;
    DateTime snapshotTime = new DateTime();
    try {
        snapshotTime = new DateTime(virtualStockLevel.getTimeTaken().getTime());
        // output data in XML format
        locationId = virtualStockLevel.getLocationId();
        out.println("<data>");
        actualQty = virtualStockLevel.getActualQty();
        out.println("<item id='actualQty'>");
        out.println("<totalVolume>");
        out.println(actualQty); //show thousands of kwacha
        out.println("</totalVolume>");
        out.println("<stockState>");
        out.println("Actual");
        out.println("</stockState>");
        out.println("</item>");

        incomingQty = virtualStockLevel.getIncomingQty();
        out.println("<item id='incomingQty'>");
        out.println("<totalVolume>");
        out.println(incomingQty); //show thousands of kwacha
        out.println("</totalVolume>");
        out.println("<stockState>");
        out.println("Incoming");
        out.println("</stockState>");
        out.println("</item>");

        outgoingQty = virtualStockLevel.getOutgoingQty();
        out.println("<item id='outgoingQty'>");
        out.println("<totalVolume>");
        out.println(outgoingQty); //show thousands of kwacha
        out.println("</totalVolume>");
        out.println("<stockState>");
        out.println("Outgoing");
        out.println("</stockState>");
        out.println("</item>");

        out.write("</data>");


    } catch (Exception ex) {
        ex.printStackTrace();
    }
%>