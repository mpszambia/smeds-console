<%@ page import="com.ads.agropay.console.services.ConsoleApplicationCore" %>
<%@ page import="com.ads.agropay.persistence.views.VirtualStockLevel" %>
<%
    Long agroDealerId = Long.valueOf(request.getParameter("agroDealerId"));
    Long contractId = Long.valueOf(request.getParameter("contractId"));
    VirtualStockLevel virtualStockLevel =
            ConsoleApplicationCore.getInstance().getBusinessResource().getContractPerformance(contractId, agroDealerId).getPayload();

    // set content type and xml tag
    response.addHeader("Expires", "-1");
    response.addHeader("Pragma", "no-cache");
    response.setContentType("text/xml");
    long contractVolume, orderedQty = 0;
    contractVolume = virtualStockLevel.getActualQty();
    orderedQty = virtualStockLevel.getIncomingQty();
    try {
        // output data in XML format
        out.println("<data>");
        out.println("<item>");
        out.println("<qty>");
        out.println(contractVolume); //show thousands of kwacha
        out.println("</qty>");
        out.println("<classification>");
        out.println("Contract Qty");
        out.println("</classification>");
        out.println("<color>");
        out.println("#FF8C00");
        out.println("</color>");
        out.println("</item>");

        out.println("<item>");
        out.println("<qty>");
        out.println(orderedQty); //show thousands of kwacha
        out.println("</qty>");
        out.println("<classification>");
        out.println("Ordered");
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