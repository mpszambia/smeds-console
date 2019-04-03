<%@ page import="com.ads.bridgeflow.core.reports.domain.ReportResult" %>
<%@ page import=" com.ads.bridgeflow.core.reports.domain.ReportRow" %>
<%@ page import=" com.ads.bridgeflow.core.reports.domain.RowCell" %>
<%@ page import="com.ads.rda.bridgeflow.console.ConsoleApplicationCore" %>
<%@ page import="com.ads.rda.bridgeflow.persistence.artefacts.enums.ReportType" %>
<%@ page import="com.ads.rda.bridgeflow.persistence.artefacts.serialization.DateArrayTransformer" %>
<%@ page import="com.mps.util.strings.StringEscaper" %>
<%@ page import="java.text.SimpleDateFormat" %>
<%@ page import="java.util.Calendar" %>
<%@ page import="java.util.Date" %>
<%@ page import="java.util.List" %>
<%--
  Created by IntelliJ IDEA.
  User: marcus.achiume
  Date: Aug 16, 2010
  Time: 10:52:25 AM
  To change this template use File | Settings | File Templates.
--%>
<%

    SimpleDateFormat dateFormat = new SimpleDateFormat("yyyy-MM-dd");
    String selectedDateValue = request.getParameter("selectedDate");
    String selectedDateField = request.getParameter("selectedField");
    String reportType = request.getParameter("reportType");
    Integer targetField = 0;

    System.out.println("reportType = " + reportType);
    if (ReportType.PERIOD_MONTH.getType().equals(reportType)) {
        targetField = Calendar.MONTH;
    } else if (ReportType.PERIOD_WEEK.getType().equals(reportType)) {
        targetField = Calendar.WEEK_OF_MONTH;
    } else if (ReportType.PERIOD_DAY.getType().equals(reportType)) {
        targetField = Calendar.DAY_OF_MONTH;
    }
    System.out.println("targetField = " + targetField);
    try {
        Date date = null;
        date = dateFormat.parse(selectedDateValue);
        String selectedDate = null;
        Integer[] dateArray = DateArrayTransformer.fromDate(date, false);
        selectedDate = DateArrayTransformer.toJSONString(dateArray, false);
        ReportResult<ReportRow> reportResult = ConsoleApplicationCore.getInstance().generateWeighStationDailyReport(selectedDate, Integer.valueOf(targetField));
        List<ReportRow> reportRows = reportResult.getReportRows();
        int totalCount = reportRows.size();
        int posStart = 0;
        out.println("<rows total_count='" + totalCount + "' pos='" + posStart + "'>");
        for (ReportRow reportRow : reportRows) {
            List<RowCell> rowCell = reportRow.getRowCells();
            out.println("<row>");
            for (RowCell cell : rowCell) {
                out.println("<cell>");
                out.println(StringEscaper.escapeXMLForMozilla(cell.getValue()));
                out.println("</cell>");
            }
            out.println("</row>");
        }
        out.write("</rows>");
    } catch (Exception e) {
        e.printStackTrace();
    }

%>