<%--
  Created by IntelliJ IDEA.
  User: david.mulenga
  Date: Jul 20, 2010
  Time: 1:01:41 PM
  To change this template use File | Settings | File Templates.
--%>

<%@ page import="com.ads.agropay.console.services.ConsoleApplicationCore" %>
<%@ page import="com.ads.agropay.persistence.views.Input" %>
<%@ page import="com.ads.agropay.persistence.views.InputCatalog" %>
<%@ page import="com.ads.agropay.persistence.views.Organization" %>
<%@ page import="com.mps.util.CurrencyFormatter" %>
<%@ taglib prefix="util" uri="mps-util" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<%@ taglib prefix="sql" uri="http://java.sun.com/jsp/jstl/sql" %>

<%

    // set content type and xml tag
    response.setContentType("text/xml");
    response.addHeader("Expires","-1");
    response.addHeader("Pragma", "no-cache");
    // define variables from incoming values
    Input input = (Input) session.getAttribute(Input.class.getName());
    InputCatalog inputCatalog = (InputCatalog) session.getAttribute(InputCatalog.class.getName());
    Organization distributor = (Organization) session.getAttribute("distributor");
    String persistenceURL = null;
    persistenceURL = ConsoleApplicationCore.getInstance().generateApplicationExternalAddress(request);
    String imageUrl = persistenceURL +input.getImageUri();
    try{
        out.println("<items>");
        out.println("<item type=\"settings\"   position=\"label-top\" labelWidth=\"auto\" />");
        out.println("<item type=\"label\" label=\"Input: "+input.getInputName()+"\"/>");
        out.println("<item type=\"label\" label=\"Manufacturer: "+input.getAgroInputSupplier().getOrganizationName()+"\"/>");
        out.println("<item type=\"label\" label=\"MSRP: K"+CurrencyFormatter.format(input.getUnitPrice(),true)+"\"/>");
        out.println("<item type=\"label\" label=\"Distributor: "+distributor.getOrganizationName()+"\"/>");
        out.println("<item type=\"input\" inputWidth=\"60\"  name=\"price\"  label=\"Distributor Price: K\"  value=\""+CurrencyFormatter.format(inputCatalog.getCatalogPrice(),true)+"\"  />");
        /*out.println("<item type=\"newcolumn\" />");
        out.println("<item type=\"image\" " +
                " inputWidth=\"350\" " +
                " inputHeight=\"350\" " +
                " imageWidth=\"225\" " +
                " imageHeight=\"225\" " +
                " name=\"product_photo\" " +
                " url='"+imageUrl+"'/>");*/

        out.write("</items>");
    }catch(Exception ex){
        ex.printStackTrace();
    }
%>
