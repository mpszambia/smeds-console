<%--
  Created by IntelliJ IDEA.
  User: Mutale Chanda
  Date: 9/23/2015
  Time: 9:08 AM
  To change this template use File | Settings | File Templates.
--%>
<%@ page import="com.ads.agropay.console.services.ConsoleApplicationCore" %>
<%@ page import="com.ads.agropay.persistence.views.VirtualStockLevel" %>
<%@ page import="org.joda.time.DateTime" %>
<%
    Long agroDealerId = Long.valueOf(request.getParameter("agroDealerId"));
    Long contractId = Long.valueOf(request.getParameter("contractId"));
    VirtualStockLevel virtualStockLevel =
            ConsoleApplicationCore.getInstance().getBusinessResource().getContractPerformance(contractId, agroDealerId).getPayload();

    System.out.println("virtualStockLevel.toXML ==> " + virtualStockLevel.toXML());

    // set content type and xml tag
    response.addHeader("Expires", "-1");
    response.addHeader("Pragma", "no-cache");
    response.setContentType("text/xml");
    long contractVolume, orderedQty, outgoingQty, soldQty = 0;
    soldQty = virtualStockLevel.getSoldQty();
    contractVolume = virtualStockLevel.getIncomingQty();
    DateTime snapshotTime = new DateTime();
    try {
        snapshotTime = new DateTime(virtualStockLevel.getTimeTaken().getTime());
        // output data in XML format
        out.println("<data>");
        out.println("<item>");
        out.println("<qty>");
        out.println(contractVolume); //show thousands of kwacha
        out.println("</qty>");
        out.println("<classification>");
        out.println("Ordered");
        out.println("</classification>");
        out.println("<color>");
        out.println("#FF8C00");
        out.println("</color>");
        out.println("</item>");

        out.println("<item>");
        out.println("<qty>");
        out.println(soldQty); //show thousands of kwacha
        out.println("</qty>");
        out.println("<classification>");
        out.println("Sold");
        out.println("</classification>");
        out.println("<color>");
        out.println("#2ECC71");
        out.println("</color>");
        out.println("</item>");

        out.write("</data>");


    } catch (Exception ex) {
        ex.printStackTrace();
    }
%>