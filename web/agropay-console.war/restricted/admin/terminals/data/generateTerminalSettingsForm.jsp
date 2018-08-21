<%--
  Created by IntelliJ IDEA.
  User: david.mulenga
  Date: Jul 20, 2010
  Time: 1:01:41 PM
  To change this template use File | Settings | File Templates.
--%>

<%@ page import="com.ads.agropay.console.services.ConsoleApplicationCore" %>
<%@ page import="com.ads.agropay.persistence.security.views.ModuleApplication" %>
<%@ page import="com.ads.agropay.persistence.security.views.UserPermission" %>
<%@ page import="com.ads.agropay.persistence.views.Terminal" %>
<%@ page import="com.ads.agropay.persistence.views.TerminalConfiguration" %>
<%@ page import="com.ads.agropay.persistence.views.TerminalConfigurationXRef" %>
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
    Terminal terminal = (Terminal) session.getAttribute(Terminal.class.getName());
    List<TerminalConfiguration> terminalConfigurationList = ConsoleApplicationCore.getInstance().getTerminalResource().getAllTerminalConfigurations().getPayload().getValues();
    List<TerminalConfigurationXRef> terminalConfigurationXRefs = terminal.getTerminalConfigurationXRefs();
    boolean checked = false;
    try {
        out.println("<items>");
        /*Start the terminalConfigurationList here*/
        List<ModuleApplication> applications = null;
        for (TerminalConfiguration terminalConfiguration : terminalConfigurationList) {
            if (terminalConfiguration.isActive()) {
                checked = false;
                for (TerminalConfigurationXRef terminalConfigurationXRef : terminalConfigurationXRefs) {
                    //is this module in the terminalConfigurationXRefs already
                    if (terminalConfigurationXRef.getTerminalConfiguration().getConfigId() == terminalConfiguration.getConfigId()) {
                        checked = true;
                        break;
                    }
                }
                out.println("<item type=\"block\" inputWidth=\"250\" >");
                out.println("<item type=\"checkbox\" name=\"" + terminalConfiguration.getConfigId() + "\" labelWidth=\"auto\" position=\"label-right\" checked=\"" + checked + "\" label=\"" + terminalConfiguration.getConfigName() + "\" >");
                applications = terminalConfiguration.getModuleApplications();
                int rows = 0;
                for (ModuleApplication moduleApplication : applications) {
                    if (moduleApplication.isActive()) {
                        checked = false;
                        for (UserPermission permission : terminalConfigurationXRefs) {
                            //is this module is in the terminalConfigurationXRefs already
                            if (permission.getApplicationId() == moduleApplication.getApplicationId()) {
                                checked = true;
                                break;
                            }
                        }
                        out.println("<item type=\"checkbox\" checked=\"" + checked + "\" name=\"" + terminalConfiguration.getCode() + "_" + terminalConfiguration.getModuleId() + "_" + moduleApplication.getCode() + "_" + moduleApplication.getApplicationId() + "\" position=\"label-right\" labelWidth=\"auto\" label=\"" + moduleApplication.getName() + "\"/>");
                        rows++;
                        if (rows > 8) {
                            /*New column*/
                            out.println("<item type=\"newcolumn\" />");
                            rows = 0;
                        }
                    }
                }
            }
            out.println("</item>");
            out.println("</item>");
            /*New column*/
            out.println("<item type=\"newcolumn\" />");
        }
        out.write("</items>");
    } catch (Exception ex) {
        ex.printStackTrace();
    }
%>
