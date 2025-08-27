package com.backend;

import com.backend.dto.ReportDTO;
import com.backend.service.ReportService;

import jakarta.inject.Inject;
import jakarta.ws.rs.GET;
import jakarta.ws.rs.Path;
import jakarta.ws.rs.Produces;
import jakarta.ws.rs.QueryParam;
import jakarta.ws.rs.core.MediaType;

@Path("/report")
public class ReportResource {

    @Inject
    ReportService reportService;

    @GET
    @Produces(MediaType.APPLICATION_JSON)
    public ReportDTO getReport(@QueryParam("empresa") String companyName) {
        if (companyName == null || companyName.trim().isEmpty()) {
            return reportService.generateMockReport("Empresa Exemplo");
        }
        return reportService.generateMockReport(companyName);
    }
}