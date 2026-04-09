// Defense Audit Rules for AuditorSEC / BRAVE1 Platform
// 15 core security rules for defense infrastructure auditing

export interface AuditRule {
  id: string;
  name: string;
  severity: 'critical' | 'high' | 'medium' | 'low';
  category: string;
  description: string;
  check: (target: unknown) => boolean;
}

export const defenseAuditRules: AuditRule[] = [
  {
    id: 'DA-001',
    name: 'Zero-Trust Network Policy Enforcement',
    severity: 'critical',
    category: 'network',
    description: 'Verify that all inter-service communication enforces mTLS and zero-trust policies',
    check: (target: unknown) => {
      const t = target as Record<string, unknown>;
      return !!(t.mtlsEnabled && t.zeroTrustPolicy);
    },
  },
  {
    id: 'DA-002',
    name: 'Encrypted Data at Rest (AES-256)',
    severity: 'critical',
    category: 'data',
    description: 'Ensure all sensitive data is encrypted at rest using AES-256 or stronger',
    check: (target: unknown) => {
      const t = target as Record<string, unknown>;
      return t.encryptionAlgorithm === 'AES-256';
    },
  },
  {
    id: 'DA-003',
    name: 'RBAC Access Control Validation',
    severity: 'critical',
    category: 'access',
    description: 'Validate role-based access control is configured per MoD Order 692',
    check: (target: unknown) => {
      const t = target as Record<string, unknown>;
      return !!(t.rbacEnabled && t.roles && Array.isArray(t.roles));
    },
  },
  {
    id: 'DA-004',
    name: 'Audit Log Integrity',
    severity: 'high',
    category: 'logging',
    description: 'Verify audit logs are tamper-proof with cryptographic hashing',
    check: (target: unknown) => {
      const t = target as Record<string, unknown>;
      return !!(t.logHashEnabled && t.logRetentionDays >= 90);
    },
  },
  {
    id: 'DA-005',
    name: 'Container Image Vulnerability Scan',
    severity: 'high',
    category: 'container',
    description: 'Ensure all container images pass vulnerability scanning before deployment',
    check: (target: unknown) => {
      const t = target as Record<string, unknown>;
      return t.imageScanStatus === 'passed' && t.criticalVulnerabilities === 0;
    },
  },
  {
    id: 'DA-006',
    name: 'Secrets Management via Vault',
    severity: 'high',
    category: 'secrets',
    description: 'Verify all secrets are stored in HashiCorp Vault or equivalent KMS',
    check: (target: unknown) => {
      const t = target as Record<string, unknown>;
      return !!(t.vaultEnabled && !t.hardcodedSecrets);
    },
  },
  {
    id: 'DA-007',
    name: 'Network Segmentation Compliance',
    severity: 'high',
    category: 'network',
    description: 'Validate proper network segmentation between classified and unclassified zones',
    check: (target: unknown) => {
      const t = target as Record<string, unknown>;
      return !!(t.networkSegmented && t.firewallRulesCount > 0);
    },
  },
  {
    id: 'DA-008',
    name: 'Multi-Factor Authentication Enforcement',
    severity: 'high',
    category: 'authentication',
    description: 'Ensure MFA is enforced for all admin and privileged user accounts',
    check: (target: unknown) => {
      const t = target as Record<string, unknown>;
      return !!(t.mfaEnabled && t.mfaEnforcedForAdmins);
    },
  },
  {
    id: 'DA-009',
    name: 'Kubernetes RBAC Policy Check',
    severity: 'high',
    category: 'kubernetes',
    description: 'Validate Kubernetes cluster RBAC policies restrict pod escalation',
    check: (target: unknown) => {
      const t = target as Record<string, unknown>;
      return !!(t.k8sRbacConfigured && !t.privilegedPodsAllowed);
    },
  },
  {
    id: 'DA-010',
    name: 'TLS Certificate Validity',
    severity: 'medium',
    category: 'tls',
    description: 'Verify TLS certificates are valid, not self-signed, and expiry > 30 days',
    check: (target: unknown) => {
      const t = target as Record<string, unknown>;
      return !!(t.tlsValid && !t.selfSigned && (t.daysToExpiry as number) > 30);
    },
  },
  {
    id: 'DA-011',
    name: 'API Rate Limiting and DDoS Protection',
    severity: 'medium',
    category: 'api',
    description: 'Ensure API endpoints have rate limiting and WAF/DDoS protection enabled',
    check: (target: unknown) => {
      const t = target as Record<string, unknown>;
      return !!(t.rateLimitEnabled && t.wafEnabled);
    },
  },
  {
    id: 'DA-012',
    name: 'Dependency Supply Chain Integrity',
    severity: 'medium',
    category: 'supply-chain',
    description: 'Verify npm/pip dependencies have no known CVEs (CVSS >= 7.0)',
    check: (target: unknown) => {
      const t = target as Record<string, unknown>;
      return !!(t.dependencyAuditPassed && (t.highCVECount as number) === 0);
    },
  },
  {
    id: 'DA-013',
    name: 'Prometheus Metrics Endpoint Security',
    severity: 'medium',
    category: 'monitoring',
    description: 'Confirm Prometheus /metrics endpoints are not publicly exposed',
    check: (target: unknown) => {
      const t = target as Record<string, unknown>;
      return !!(t.metricsEndpointSecured && !t.metricsPubliclyExposed);
    },
  },
  {
    id: 'DA-014',
    name: 'Backup and Recovery Point Validation',
    severity: 'medium',
    category: 'resilience',
    description: 'Verify automated backups exist and recovery point objective (RPO) <= 1 hour',
    check: (target: unknown) => {
      const t = target as Record<string, unknown>;
      return !!(t.backupsEnabled && (t.rpoHours as number) <= 1);
    },
  },
  {
    id: 'DA-015',
    name: 'Incident Response Runbook Presence',
    severity: 'low',
    category: 'process',
    description: 'Ensure incident response runbooks are documented and accessible',
    check: (target: unknown) => {
      const t = target as Record<string, unknown>;
      return !!(t.runbookDocumented && t.runbookLastUpdated);
    },
  },
];

export default defenseAuditRules;
