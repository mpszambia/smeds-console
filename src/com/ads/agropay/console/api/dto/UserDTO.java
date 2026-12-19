package com.ads.agropay.console.api.dto;

import com.ads.agropay.persistence.security.views.Location;
import com.ads.agropay.persistence.security.views.Role;
import com.ads.agropay.persistence.security.views.User;

import java.util.ArrayList;
import java.util.HashMap;
import java.util.List;
import java.util.Map;

/**
 * User Data Transfer Object for API responses
 * Simplified view of User entity without sensitive data
 */
public class UserDTO {
    private long userId;
    private String username;
    private String firstName;
    private String lastName;
    private String email;
    private String phoneNumber;
    private RoleDTO role;
    private LocationDTO location;
    private List<String> modules; // Module codes user can access
    private Map<String, List<String>> moduleApplications; // Module -> Application codes

    public UserDTO() {
    }

    /**
     * Create UserDTO from User entity
     */
    public static UserDTO fromUser(User user) {
        if (user == null) {
            return null;
        }

        UserDTO dto = new UserDTO();
        dto.setUserId(user.getUserId());
        dto.setUsername(user.getUserName());
        dto.setFirstName(user.getFirstName());
        dto.setLastName(user.getLastName());
        dto.setEmail(user.getEmail());
        dto.setPhoneNumber(user.getPhoneNumber());

        // Map role
        if (user.getRole() != null) {
            dto.setRole(RoleDTO.fromRole(user.getRole()));
        }

        // Map location
        if (user.getLocation() != null) {
            dto.setLocation(LocationDTO.fromLocation(user.getLocation()));
        }

        // Parse module codes
        String moduleCodes = user.getModuleCodes();
        if (moduleCodes != null && !moduleCodes.isEmpty()) {
            List<String> moduleList = new ArrayList<>();
            String[] codes = moduleCodes.split(",");
            for (String code : codes) {
                moduleList.add(code.trim());
            }
            dto.setModules(moduleList);
        } else {
            dto.setModules(new ArrayList<>());
        }

        // Initialize module applications map (will be populated by controller)
        dto.setModuleApplications(new HashMap<>());

        return dto;
    }

    // Getters and Setters
    public long getUserId() {
        return userId;
    }

    public void setUserId(long userId) {
        this.userId = userId;
    }

    public String getUsername() {
        return username;
    }

    public void setUsername(String username) {
        this.username = username;
    }

    public String getFirstName() {
        return firstName;
    }

    public void setFirstName(String firstName) {
        this.firstName = firstName;
    }

    public String getLastName() {
        return lastName;
    }

    public void setLastName(String lastName) {
        this.lastName = lastName;
    }

    public String getEmail() {
        return email;
    }

    public void setEmail(String email) {
        this.email = email;
    }

    public String getPhoneNumber() {
        return phoneNumber;
    }

    public void setPhoneNumber(String phoneNumber) {
        this.phoneNumber = phoneNumber;
    }

    public RoleDTO getRole() {
        return role;
    }

    public void setRole(RoleDTO role) {
        this.role = role;
    }

    public LocationDTO getLocation() {
        return location;
    }

    public void setLocation(LocationDTO location) {
        this.location = location;
    }

    public List<String> getModules() {
        return modules;
    }

    public void setModules(List<String> modules) {
        this.modules = modules;
    }

    public Map<String, List<String>> getModuleApplications() {
        return moduleApplications;
    }

    public void setModuleApplications(Map<String, List<String>> moduleApplications) {
        this.moduleApplications = moduleApplications;
    }

    /**
     * Role DTO
     */
    public static class RoleDTO {
        private long roleId;
        private String roleName;
        private String description;

        public static RoleDTO fromRole(Role role) {
            if (role == null) {
                return null;
            }
            RoleDTO dto = new RoleDTO();
            dto.setRoleId(role.getRoleId());
            dto.setRoleName(role.getRoleName());
            dto.setDescription(role.getDescription());
            return dto;
        }

        public long getRoleId() {
            return roleId;
        }

        public void setRoleId(long roleId) {
            this.roleId = roleId;
        }

        public String getRoleName() {
            return roleName;
        }

        public void setRoleName(String roleName) {
            this.roleName = roleName;
        }

        public String getDescription() {
            return description;
        }

        public void setDescription(String description) {
            this.description = description;
        }
    }

    /**
     * Location DTO
     */
    public static class LocationDTO {
        private long locationId;
        private String locationName;
        private String parentOrganizationName;

        public static LocationDTO fromLocation(Location location) {
            if (location == null) {
                return null;
            }
            LocationDTO dto = new LocationDTO();
            dto.setLocationId(location.getLocationId());
            dto.setLocationName(location.getLocationName());
            dto.setParentOrganizationName(location.getParentOrganizationName());
            return dto;
        }

        public long getLocationId() {
            return locationId;
        }

        public void setLocationId(long locationId) {
            this.locationId = locationId;
        }

        public String getLocationName() {
            return locationName;
        }

        public void setLocationName(String locationName) {
            this.locationName = locationName;
        }

        public String getParentOrganizationName() {
            return parentOrganizationName;
        }

        public void setParentOrganizationName(String parentOrganizationName) {
            this.parentOrganizationName = parentOrganizationName;
        }
    }
}
