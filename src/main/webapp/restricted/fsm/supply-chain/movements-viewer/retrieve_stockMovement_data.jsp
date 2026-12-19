<%--
  Created by IntelliJ IDEA.
  User: marcus.achiume
  Date: Jul 20, 2010
  Time: 1:01:41 PM
  To change this template use File | Settings | File Templates.
--%>

<%@ page import="com.ads.agropay.console.services.ConsoleApplicationCore" %>
<%@ page import="com.ads.agropay.persistence.rest.resources.StockMovementResource" %>
<%@ page import="com.ads.agropay.persistence.security.views.Location" %>
<%@ page import="com.ads.agropay.persistence.security.views.User" %>
<%@ page import="com.ads.agropay.persistence.views.Organization" %>
<%@ page import="com.ads.agropay.persistence.views.StockMovement" %>
<%@ page import="com.ads.agropay.persistence.views.enums.ProductType" %>
<%@ page import="com.mps.util.CurrencyFormatter" %>
<%@ page import="java.text.SimpleDateFormat" %>
<%@ page import="java.util.List" %>


<%
    // set content type and xml tag
    response.addHeader("Expires", "-1");
    response.addHeader("Pragma", "no-cache");
    response.setContentType("text/xml");
    User currentUser = (User) session.getAttribute(User.SessionAttributeName);
    Long organizationId = currentUser.getOrganizationId();
    Boolean active = true;
    String posStart = request.getParameter("posStart");
    if (posStart == null) {
        posStart = "0";
    }
    String count = request.getParameter("count");
    if (count == null) {
        count = "100";
    }
    try {
        StockMovementResource stockMovementResource = ConsoleApplicationCore.getInstance().getStockMovementResource();
        List<StockMovement> stockMovements = stockMovementResource.getAllStockMovementsForOrganization(organizationId, ProductType.INPUT.getType()).getPayload().getValues();
        int totalCount = stockMovements.size();
        SimpleDateFormat dateFormat = new SimpleDateFormat("dd/MM/yy HH:mm");
        Organization owner = null;
        long provinceId;
        int counter = Integer.parseInt(posStart) + 1;
        String productName;
        String contextPath = application.getContextPath();
        Location origin, destination;
        String img = null, fullName = null;
        out.println("<rows total_count='" + totalCount + "' pos='" + posStart + "'>");
        for (StockMovement stockMovement : stockMovements) {
            long stockMovementId = stockMovement.getStockMovementId();
            String stockMovementNumber = stockMovement.getStockMovementNumber();
            owner = stockMovement.getStockOwner();
            productName = stockMovement.getProductName();
            Double qty = stockMovement.getQty();
            origin = stockMovement.getOrigin();
            destination = stockMovement.getDestination();
            long createdById = stockMovement.getCreatedBy();
            User createdBy = ConsoleApplicationCore.getInstance().getUser(createdById);
            if (createdBy != null) {
                fullName = createdBy.getFullName();
            } else {
                fullName = "-";
            }
            String creationTime = dateFormat.format(stockMovement.getCreationTime());
            String status = stockMovement.getStockMovementStatus().toString();
            String identifier = stockMovementId + "|" + origin.getLocationId() + "|" + destination.getLocationId();

            if (true) {
                img = contextPath + "/dhtmlx/datagrid/codebase/imgs/green.gif";
            } else {
                img = contextPath + "/dhtmlx/datagrid/codebase/imgs/red.gif";
            }

            out.println("<row id='" + identifier + "'>");
            out.println("<cell>");
            out.println(counter);
            out.println("</cell>");
            out.println("<cell>");
            out.println(img);
            out.println("</cell>");
            out.println("<cell>");
            out.println(stockMovementNumber);
            out.println("</cell>");
            out.println("<cell>");
            out.println(owner.getOrganizationName());
            out.println("</cell>");
            out.println("<cell>");
            out.println(productName);
            out.println("</cell>");
            out.println("<cell>");
            out.println(CurrencyFormatter.format(qty));
            out.println("</cell>");
            out.println("<cell>");
            out.println(origin.getLocationName());
            out.println("</cell>");
            out.println("<cell>");
            out.println(destination.getLocationName());
            out.println("</cell>");
            out.println("<cell>");
            out.println(status);
            out.println("</cell>");
            out.println("<cell>");
            out.println(fullName);
            out.println("</cell>");
            out.println("<cell>");
            out.println(creationTime);
            out.println("</cell>");
            out.println("</row>");
            counter++;
        }

        out.write("</rows>");
    } catch (Exception ex) {
        ex.printStackTrace();
    } finally {


    }


%>
