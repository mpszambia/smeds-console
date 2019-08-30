<%@ page import="com.ads.agropay.console.services.ConsoleApplicationCore" %>
<%@ page import="com.ads.agropay.persistence.rest.resources.BeneficiaryMobileNumberResource" %>
<%@ page import="com.ads.agropay.persistence.views.MobilePhoneNumber" %>
<%@ page import="java.util.Objects" %>
<%@ page contentType="text/html" %>

<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<%@ taglib prefix="sql" uri="http://java.sun.com/jsp/jstl/sql" %>
<%@ taglib prefix="util" uri="mps-util" %>
<util:noCache/>
<%

    String output = "-4|Unknown error.";

    try {

        Long mobileId = Long.valueOf(request.getParameter("mobileId"));
        String fieldName = request.getParameter("fieldName");
        boolean fieldValue = Boolean.parseBoolean(request.getParameter("fieldValue"));
        BeneficiaryMobileNumberResource mobileNumberResource = ConsoleApplicationCore.getInstance().getBeneficiaryMobileNumberResource();
        MobilePhoneNumber mobilePhoneNumber  = mobileNumberResource.getMobileById(mobileId).getPayload();
        String updateValue = "";
        boolean updated = false;
        if (mobilePhoneNumber != null && mobilePhoneNumber.objectValid()) {
            output = "4|No action taken, field not recognized.";
            if (Objects.equals(fieldName, "isPrimary")) {
                mobilePhoneNumber.setPrimary(fieldValue);
                mobileNumberResource.update(mobilePhoneNumber);
                updated = true;
            }else if (Objects.equals(fieldName, "active")) {
                mobilePhoneNumber.setActive(fieldValue);
                mobileNumberResource.update(mobilePhoneNumber);
                updated = true;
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

