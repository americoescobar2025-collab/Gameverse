package com.gameverse.spring;

import java.math.BigDecimal;

public class AdminDashboardResumen {

    private final BigDecimal ingresosMes;
    private final int ventasMes;

    public AdminDashboardResumen(BigDecimal ingresosMes, int ventasMes) {
        this.ingresosMes = ingresosMes;
        this.ventasMes = ventasMes;
    }

    public BigDecimal getIngresosMes() {
        return ingresosMes;
    }

    public int getVentasMes() {
        return ventasMes;
    }
}
