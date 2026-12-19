<%@ page import="com.ads.agropay.console.services.ConsoleApplicationCore" %>
<%@ page import="com.ads.agropay.persistence.rest.resources.SchemeResource" %>
<%@ page import="com.ads.agropay.persistence.views.Scheme" %>
<%@ page import="com.ads.agropay.persistence.views.enums.SchemeFarmerVisibility" %>
<%@ page import="com.ads.agropay.persistence.views.enums.SchemeType" %>
<%@ page import="java.util.Objects" %>
<%@ page contentType="text/html" %>

<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<%@ taglib prefix="sql" uri="http://java.sun.com/jsp/jstl/sql" %>
<%@ taglib prefix="util" uri="mps-util" %>
<util:noCache/>
<%

    String output = "-4|Unknown error.";

    try {

        String fieldName = request.getParameter("fieldName");
        String fieldValue = request.getParameter("fieldValue");
        SchemeResource schemeResource = ConsoleApplicationCore.getInstance().getSchemeResource();
        Scheme scheme = (Scheme) session.getAttribute(Scheme.class.getName());
        String updateValue = "";
        boolean updated = false;
        if (scheme != null && scheme.objectValid()) {
            output = "4|No action taken, field not recognized.";
            if (Objects.equals(fieldName, "schemeStatus")) {
                scheme.setActive(Boolean.parseBoolean(fieldValue));
                updated = schemeResource.updateSchemeStatus(scheme.getSchemeId(),scheme.isActive()).getPayload();
                updateValue = updated?"Yes":"No";
            } else if (Objects.equals(fieldName, "schemeFarmerVisibility")) {
                updated = schemeResource.updateSchemeProperty(scheme.getSchemeId(),"schemeFarmerVisibility",fieldValue).getPayload();
                updateValue = updated ? SchemeFarmerVisibility.resolve(fieldValue).getReadableValue() : scheme.getSchemeFarmerVisibility().getReadableValue();
                scheme.setSchemeFarmerVisibility(SchemeFarmerVisibility.resolve(fieldValue));
            }else if (Objects.equals(fieldName, "schemeType")) {
                updated = schemeResource.updateSchemeProperty(scheme.getSchemeId(),"schemeType",fieldValue).getPayload();
                updateValue = updated ? SchemeType.resolve(fieldValue).getReadableValue() : scheme.getSchemeType().getReadableValue();
                scheme.setSchemeType(SchemeType.resolve(fieldValue));
            }
            if (updated) {
                output = "0|" + updateValue;
            }
        }

    } catch (Exception ex) {
        ex.printStackTrace();
        output = "-4|Update failed.";
    }
    out.print(output);
%>

