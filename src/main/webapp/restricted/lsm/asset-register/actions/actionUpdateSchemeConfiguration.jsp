<%@ page import="com.ads.agropay.console.services.ConsoleApplicationCore" %>
<%@ page import="com.ads.agropay.persistence.rest.resources.SchemeResource" %>
<%@ page import="com.ads.agropay.persistence.security.views.User" %>
<%@ page import="com.ads.agropay.persistence.views.RestResponse" %>
<%@ page import="com.ads.agropay.persistence.views.Scheme" %>
<%@ page import="com.ads.agropay.persistence.views.SchemeConfigurationXRef" %>
<%@ page import="com.ads.agropay.persistence.views.enums.SchemeType" %>
<%@ page contentType="text/html" %>

<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<%@ taglib prefix="sql" uri="http://java.sun.com/jsp/jstl/sql" %>
<%@ taglib prefix="util" uri="mps-util" %>
<util:noCache/>
<%

    String output = "-4|Unknown error.";
    User user = (User) session.getAttribute(User.SessionAttributeName);
    Scheme scheme = (Scheme) session.getAttribute(Scheme.class.getName());
    SchemeResource schemeResource = ConsoleApplicationCore.getInstance().getSchemeResource();
    boolean success = false;
    String message = null;
    String payLoad = null;
    try {

        Long schemeId = scheme.getSchemeId();
        String[] values = null;
        String compositeIdentifier = request.getParameter("configId");
        values = compositeIdentifier.split("@");
        if (values.length > 1) {
            if (values[0].equals("type")) {

                SchemeType schemeType = SchemeType.resolve(values[1]);
                Boolean state = Boolean.valueOf(request.getParameter("state"));
                RestResponse<Boolean> restResponse = schemeResource.updateSchemeType(scheme.getSchemeId(),schemeType.getType(),state);
                success = restResponse.isSuccess();
                message = restResponse.getMessage();
                payLoad = restResponse.getPayload().toString();

                if (success) {
                    output = "0|" + payLoad;
                } else {
                    output = "-1|" + message;
                }

            } else if (values[0].equals("configId")) {
                long configId = Long.parseLong(values[1]);
                Boolean state = Boolean.valueOf(request.getParameter("state"));

                if (state) {
                    SchemeConfigurationXRef schemeConfigurationXRef = new SchemeConfigurationXRef();
                    schemeConfigurationXRef.setSchemeId(schemeId);
                    schemeConfigurationXRef.setConfigId(configId);
                    schemeConfigurationXRef.setCreatedBy(user.getUserId());
                    RestResponse<Long> restResponse = schemeResource.setSchemeConfiguration(schemeConfigurationXRef);
                    success = restResponse.isSuccess();
                    message = restResponse.getMessage();
                    payLoad = restResponse.getPayload().toString();

                } else {
                    RestResponse<Boolean> restResponse = schemeResource.clearSchemeConfiguration(schemeId, configId);
                    success = restResponse.isSuccess();
                    message = restResponse.getMessage();
                    payLoad = restResponse.getPayload().toString();
                }

                if (success) {
                    output = "0|" + payLoad;
                } else {
                    output = "-1|" + message;
                }

            }
        }
    } catch(Throwable ex){
        ex.printStackTrace();
        output = "-4|Action failed. " + ex.getMessage();
    }
    System.out.println("output ==> " + output);
    out.print(output);

%>

