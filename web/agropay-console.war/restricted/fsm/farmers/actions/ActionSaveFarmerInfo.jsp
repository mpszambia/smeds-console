<%@ page import="com.ads.agropay.console.services.ConsoleApplicationCore" %>
<%@ page import="com.ads.agropay.persistence.rest.resources.BeneficiaryMobileNumberResource" %>
<%@ page import="com.ads.agropay.persistence.views.Beneficiary" %>
<%@ page import="com.ads.agropay.persistence.views.MobilePhoneNumber" %>
<%@ page import="com.ads.agropay.persistence.views.RestResponse" %>
<%@ page contentType="text/html" %>

<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<%@ taglib prefix="sql" uri="http://java.sun.com/jsp/jstl/sql" %>
<%
    String output = "-4|Unknown error.";
    Beneficiary beneficiary = null;
    try {
        Boolean update = Boolean.valueOf(request.getParameter("update"));
        System.out.println("update = " + update);

        RestResponse<Beneficiary> restResponse = null;

        String fname = request.getParameter("fname");
        String lname = request.getParameter("lname");
        String nrc = request.getParameter("nrc");
        String cellphone = request.getParameter("cellphone");
        String coopId = request.getParameter("coopId");
        String email = request.getParameter("email");
        String composite = request.getParameter("locationId");
        String[] values = composite.split("-");
        Long locationId = new Long(values[0]);
        Long townId = new Long(values[1]);
        beneficiary = (Beneficiary) session.getAttribute(Beneficiary.class.getName());

        BeneficiaryMobileNumberResource beneficiaryMobileNumberResource = ConsoleApplicationCore.getInstance().getBeneficiaryMobileNumberResource();

        beneficiary.setFirstName(fname);
        beneficiary.setLastName(lname);
        beneficiary.setActiveMobileNumber(cellphone);
        beneficiary.setCoopId(coopId);
        beneficiary.setNRC(nrc);
        beneficiary.setEmail(email);
        beneficiary.setRegistrationLocationId(locationId);
        beneficiary.setTownId(townId);
        if (update) {
            restResponse = ConsoleApplicationCore.getInstance().getBeneficiaryResource().updateBeneficiary(beneficiary);
            if (restResponse.isSuccess()) {
                output = "0|Success";
                //now update the mobile number
                boolean exists = beneficiaryMobileNumberResource.isRegistered(cellphone).getPayload();
                if(!exists){
                    MobilePhoneNumber mobilePhoneNumber = new MobilePhoneNumber(cellphone);
                    mobilePhoneNumber.setBeneficiary(beneficiary);
                    mobilePhoneNumber.setPrimary(true);
                    mobilePhoneNumber.setActive(true);
                    beneficiaryMobileNumberResource.create(mobilePhoneNumber);
                    output = "0|Success";
                }else{
                    output = "0|Mobile number "+cellphone+" exists.";
                }
            } else {
                //some disaster at the db end
                output = "4|"+restResponse.getMessage();
            }
        }
    } catch (Exception ex) {
        output = "-4|Internal server error. " + ex.getMessage() + ".";
        ex.printStackTrace();
    }
    out.print(output);

%>

