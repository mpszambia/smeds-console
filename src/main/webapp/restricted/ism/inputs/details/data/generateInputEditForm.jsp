<%--
  Created by IntelliJ IDEA.
  User: david.mulenga
  Date: Jul 20, 2010
  Time: 1:01:41 PM
  To change this template use File | Settings | File Templates.
--%>

<%@ page import="com.ads.agropay.console.services.ConsoleApplicationCore" %>
<%@ page import="com.ads.agropay.persistence.views.Input" %>
<%@ page import="com.ads.agropay.persistence.views.InputType" %>
<%@ page import="com.mps.util.CurrencyFormatter" %>
<%@ page import="java.util.List" %>
<%@ taglib prefix="util" uri="mps-util" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<%@ taglib prefix="sql" uri="http://java.sun.com/jsp/jstl/sql" %>

<%

    // set content type and xml tag
    response.setContentType("text/xml");
    response.addHeader("Expires", "-1");
    response.addHeader("Pragma", "no-cache");
    // define variables from incoming values
    Input input = (Input) session.getAttribute(Input.class.getName());
    List<InputType> inputTypes = ConsoleApplicationCore.getInstance().getInputsResource().getAllInputTypes().getPayload().getValues();

    try {
        out.println("<items>");
        out.println("<item type=\"settings\"   position=\"label-left\" labelWidth=\"auto\" />");
        out.println("<item type=\"label\" label=\"Input: " + input.getInputName() + "\"/>");
        out.println("<item type=\"label\" label=\"Manufacturer: " + input.getAgroInputSupplier().getOrganizationName() + "\"/>");
        out.println("<item type=\"input\" inputWidth=\"240\" name=\"description\"   label=\"Description:\" value=\"" + input.getInputDescription() + "\"  />");
        out.println("<item type=\"combo\" name=\"type\"   label=\"Type:\" >");
        for (InputType inputType : inputTypes) {
            if (inputType.getTypeId().equals(input.getInputType().getTypeId())) {
                out.println("<option text=\"" + inputType.getTypeName() + "\" value=\"" + inputType.getTypeId() + "\" selected=\"true\" />");
            } else {
                out.println("<option text=\"" + inputType.getTypeName() + "\" value=\"" + inputType.getTypeId() + "\" />");
            }
        }
        out.println("</item>");
        out.println("<item type=\"input\" inputWidth=\"120\" name=\"code\"   label=\"Manufacturer Code\" value=\"" + input.getVendorProductId() + "\"  />");
        out.println("<item type=\"input\" inputWidth=\"60\"  name=\"price\"  label=\"MSRP: K\"  value=\"" + CurrencyFormatter.format(input.getUnitPrice(), true) + "\"  />");
        out.write("</items>");
    } catch (Exception ex) {
        ex.printStackTrace();
    }
%>
