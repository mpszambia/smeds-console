package com.ads.agropay.console.api.dto;

import com.ads.agropay.persistence.security.views.Module;
import com.ads.agropay.persistence.security.views.ModuleApplication;

import java.util.ArrayList;
import java.util.List;

/**
 * Module Data Transfer Object for API responses
 */
public class ModuleDTO {
    private long moduleId;
    private String code;
    private String name;
    private List<ApplicationDTO> applications;

    public ModuleDTO() {
    }

    /**
     * Create ModuleDTO from Module entity
     */
    public static ModuleDTO fromModule(Module module) {
        if (module == null) {
            return null;
        }

        ModuleDTO dto = new ModuleDTO();
        dto.setModuleId(module.getModuleId());
        dto.setCode(module.getCode());
        dto.setName(module.getName());

        // Map applications
        List<ApplicationDTO> apps = new ArrayList<>();
        if (module.getModuleApplications() != null) {
            for (ModuleApplication app : module.getModuleApplications()) {
                if (app.isActive()) {
                    apps.add(ApplicationDTO.fromApplication(app));
                }
            }
        }
        dto.setApplications(apps);

        return dto;
    }

    // Getters and Setters
    public long getModuleId() {
        return moduleId;
    }

    public void setModuleId(long moduleId) {
        this.moduleId = moduleId;
    }

    public String getCode() {
        return code;
    }

    public void setCode(String code) {
        this.code = code;
    }

    public String getName() {
        return name;
    }

    public void setName(String name) {
        this.name = name;
    }

    public List<ApplicationDTO> getApplications() {
        return applications;
    }

    public void setApplications(List<ApplicationDTO> applications) {
        this.applications = applications;
    }

    /**
     * Module Application DTO
     */
    public static class ApplicationDTO {
        private long applicationId;
        private String code;
        private String name;
        private String description;
        private String icon;
        private String url;
        private int displayOrder;
        private boolean dynamic;

        public static ApplicationDTO fromApplication(ModuleApplication app) {
            if (app == null) {
                return null;
            }

            ApplicationDTO dto = new ApplicationDTO();
            dto.setApplicationId(app.getApplicationId());
            dto.setCode(app.getCode());
            dto.setName(app.getName());
            dto.setDescription(app.getDescription());
            dto.setIcon(app.getIcon());
            dto.setUrl(app.getUrl());
            dto.setDisplayOrder(app.getDisplayOrder());
            dto.setDynamic(app.isDynamic());

            return dto;
        }

        public long getApplicationId() {
            return applicationId;
        }

        public void setApplicationId(long applicationId) {
            this.applicationId = applicationId;
        }

        public String getCode() {
            return code;
        }

        public void setCode(String code) {
            this.code = code;
        }

        public String getName() {
            return name;
        }

        public void setName(String name) {
            this.name = name;
        }

        public String getDescription() {
            return description;
        }

        public void setDescription(String description) {
            this.description = description;
        }

        public String getIcon() {
            return icon;
        }

        public void setIcon(String icon) {
            this.icon = icon;
        }

        public String getUrl() {
            return url;
        }

        public void setUrl(String url) {
            this.url = url;
        }

        public int getDisplayOrder() {
            return displayOrder;
        }

        public void setDisplayOrder(int displayOrder) {
            this.displayOrder = displayOrder;
        }

        public boolean isDynamic() {
            return dynamic;
        }

        public void setDynamic(boolean dynamic) {
            this.dynamic = dynamic;
        }
    }
}
