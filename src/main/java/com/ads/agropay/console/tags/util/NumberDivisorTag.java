package com.ads.agropay.console.tags.util;

import org.apache.taglibs.standard.lang.support.ExpressionEvaluatorManager;

import jakarta.servlet.jsp.JspException;
import jakarta.servlet.jsp.tagext.TagSupport;

/**
 * Created by IntelliJ IDEA.
 * User: Marcus Achiume
 * Date: Jun 1, 2004
 * Time: 7:05:18 PM
 * To change this template use File | Settings | File Templates.
 */
public class NumberDivisorTag extends TagSupport {

    private String m_dividend;
    private String m_divisor;
    private String m_significantFigures;

    public String getSignificantFigures() {
        return m_significantFigures;
    }

    public void setSignificantFigures(String m_significant) {
        this.m_significantFigures = m_significant;
    }

    public NumberDivisorTag() {
        m_dividend = null;
        m_divisor = null;
    }

    public String getDivisor() {
        return m_divisor;
    }

    public void setDivisor(String divisor) {
        this.m_divisor = divisor;
    }

    public String getDividend() {
        return m_dividend;
    }

    public void setDividend(String dividend) {
        this.m_dividend = dividend;
    }

    public final int doStartTag() throws JspException {

        String dividendTemp = null;
        String divisorTemp = null;
        String significantTemp = null;
        long quotient = -1;
        long mod = -1;

        dividendTemp = (String) ExpressionEvaluatorManager.evaluate("dividendTemp", m_dividend, String.class, this, pageContext);
        divisorTemp = (String) ExpressionEvaluatorManager.evaluate("divisorTemp", m_divisor, String.class, this, pageContext);
        significantTemp = (String) ExpressionEvaluatorManager.evaluate("significantTemp", m_significantFigures, String.class, this, pageContext);

        if ((dividendTemp == null) || (dividendTemp.length() == 0) || (divisorTemp == null) || (divisorTemp.length() == 0) || (significantTemp == null) || (significantTemp.length() == 0)) {
            dividendTemp = "0";
            divisorTemp = "0";
            significantTemp = "0";
        }
        Long dividend = new Long(dividendTemp);
        Long divisor = new Long(divisorTemp);
        Long significantFigures = new Long(significantTemp);
        quotient = dividend.longValue() / divisor.longValue();
        mod = dividend.longValue() % divisor.longValue();

        int length = String.valueOf(mod).length();
        if (length > significantFigures.intValue()) {//we have more significant figures than asked for
            //so we trim it down
            String temp = String.valueOf(mod);
            temp = temp.substring(0, significantFigures.intValue());
            mod = Long.valueOf(temp).longValue();
        }

        try {
            super.pageContext.getOut().write(String.valueOf(quotient) + "." + String.valueOf(mod));
        } catch (Exception exception) {
            throw new JspException("Could not write Quotient: " + exception.getMessage());
        }
        return SKIP_BODY;

    }

    public void release() {
        this.m_dividend = null;
        this.m_divisor = null;
        super.release();
    }

}
