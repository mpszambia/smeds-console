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

        String fieldName = request.getParameter("fieldName");
        String fieldValue = request.getParameter("fieldValue");
        MobilePhoneNumber mobilePhoneNumber = (MobilePhoneNumber) session.getAttribute(MobilePhoneNumber.class.getName());
        BeneficiaryMobileNumberResource mobileNumberResource = ConsoleApplicationCore.getInstance().getBeneficiaryMobileNumberResource();
        String updateValue = "";
        boolean updated = false;
        if (mobilePhoneNumber != null && mobilePhoneNumber.objectValid()) {
            if(!mobileNumberResource.isRegistered(mobilePhoneNumber.getPhoneNumber()).getPayload()) {
                long mobileId = mobilePhoneNumber.getPhoneNumberId();
                output = "4|No action taken, field not recognized.";
                if (Objects.equals(fieldName, "phoneNumber")) {
                    mobilePhoneNumber.setPhoneNumber(fieldValue);
                    mobileNumberResource.update(mobilePhoneNumber);
                    mobilePhoneNumber = mobileNumberResource.getMobileById(mobileId).getPayload();
                    updateValue = mobilePhoneNumber.getPhoneNumber();
                    updated = true;
                }
                if (updated) {
                    output = "0|" + updateValue;
                }
            }else{
                output = "-1|Mobile number "+fieldValue+" is already registered on Agropay.";
            }
        }

    } catch (Exception ex) {
        ex.printStackTrace();
        output = "-4|Update failed.";
    }
    out.print(output);

%>

