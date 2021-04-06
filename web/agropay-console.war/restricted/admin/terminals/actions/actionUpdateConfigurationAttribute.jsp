<%@ page import="com.ads.agropay.console.services.ConsoleApplicationCore" %>
<%@ page import="com.ads.agropay.persistence.rest.resources.TerminalResource" %>
<%@ page import="com.ads.agropay.persistence.security.views.User" %>
<%@ page import="com.ads.agropay.persistence.views.*" %>
<%@ page contentType="text/html" %>

<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<%@ taglib prefix="sql" uri="http://java.sun.com/jsp/jstl/sql" %>
<%@ taglib prefix="util" uri="mps-util" %>
<util:noCache/>
<%

    String output = "-4|Unknown error.";
    User user = (User) session.getAttribute(User.SessionAttributeName);
    Terminal terminal = (Terminal) session.getAttribute(Terminal.class.getName());
    Long terminalId = terminal.getTerminalId();
    String configType = null;
    try {

        String compositeIdentifier = request.getParameter("configId");
        boolean state = Boolean.valueOf(request.getParameter("state"));
        if (compositeIdentifier != null && compositeIdentifier.contains("_")) {
            String[] values = compositeIdentifier.split("_");
            for (String value : values) {
                System.out.println("value = " + value);
            }
            System.out.println("state = " + state);
            if(values.length > 1) {
                configType = values[0];

                boolean success = false;
                String message = null;
                String payLoad = null;
                TerminalResource terminalResource = ConsoleApplicationCore.getInstance().getTerminalResource();
                if (configType.contains(TerminalConfiguration.class.getName())) {
                    long settingId = Long.parseLong(values[1]);
                    if (state) {
                        TerminalConfigurationXRef terminalConfigurationXRef = new TerminalConfigurationXRef();
                        terminalConfigurationXRef.setTerminalId(terminalId);
                        terminalConfigurationXRef.setSettingId(settingId);
                        terminalConfigurationXRef.setCreatedBy(user.getUserId());
                        RestResponse<Long> restResponse = terminalResource.setTerminalConfiguration(terminalConfigurationXRef);
                        success = restResponse.isSuccess();
                        message = restResponse.getMessage();
                        payLoad = restResponse.getPayload().toString();

                    } else {
                        RestResponse<Boolean> restResponse = terminalResource.clearTerminalConfiguration(terminalId, settingId);
                        success = restResponse.isSuccess();
                        message = restResponse.getMessage();
                        payLoad = restResponse.getPayload().toString();
                    }
                }else if(configType.contains(TerminalSubConfiguration.class.getName())){
                    long settingId = Long.parseLong(values[1]);
                    long subConfigId = Long.parseLong(values[2]);
                    if (state) {
                        TerminalConfigurationXRef terminalConfigurationXRef = new TerminalConfigurationXRef();
                        terminalConfigurationXRef.setTerminalId(terminalId);
                        terminalConfigurationXRef.setSettingId(settingId);
                        terminalConfigurationXRef.setSubConfigId(subConfigId);
                        terminalConfigurationXRef.setCreatedBy(user.getUserId());
                        RestResponse<Long> restResponse = terminalResource.setTerminalConfiguration(terminalConfigurationXRef);
                        success = restResponse.isSuccess();
                        message = restResponse.getMessage();
                        payLoad = restResponse.getPayload().toString();

                    } else {
                        RestResponse<Boolean> restResponse = terminalResource.clearTerminalSubConfiguration(terminalId, settingId,subConfigId);
                        success = restResponse.isSuccess();
                        message = restResponse.getMessage();
                        payLoad = restResponse.getPayload().toString();
                    }
                }else if(configType.contains(TerminalTertiaryConfiguration.class.getName())){
                    long tertiaryId = Long.parseLong(values[1]);
                    long subConfigId = Long.parseLong(values[2]);
                    long parentSettingId = Long.parseLong(values[3]);
                    if (state) {
                        TerminalConfigurationXRef terminalConfigurationXRef = new TerminalConfigurationXRef();
                        terminalConfigurationXRef.setTerminalId(terminalId);
                        terminalConfigurationXRef.setTertiaryId(tertiaryId);
                        terminalConfigurationXRef.setSettingId(parentSettingId);
                        terminalConfigurationXRef.setSubConfigId(subConfigId);
                        terminalConfigurationXRef.setCreatedBy(user.getUserId());
                        RestResponse<Long> restResponse = terminalResource.setTerminalConfiguration(terminalConfigurationXRef);
                        success = restResponse.isSuccess();
                        message = restResponse.getMessage();
                        payLoad = restResponse.getPayload().toString();

                    } else {
                        RestResponse<Boolean> restResponse = terminalResource.clearTerminalTertiaryConfiguration(terminalId, tertiaryId,subConfigId);
                        success = restResponse.isSuccess();
                        message = restResponse.getMessage();
                        payLoad = restResponse.getPayload().toString();
                    }
                }

                if (success) {
                    output = "0|" + payLoad;
                    //and reload the terminal
                    terminal = terminalResource.getTerminal(terminalId).getPayload();
                    session.setAttribute(Terminal.class.getName(),terminal);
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

