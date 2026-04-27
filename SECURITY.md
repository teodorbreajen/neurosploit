# NeuroSploit Security Policy

## Purpose

This document outlines the security requirements and acceptable use policy for NeuroSploit.

## Scope

This policy applies to all users and operators of the NeuroSploit system.

## Security Controls

### Required Controls

1. **Network Isolation**
   - Always run in isolated Docker network
   - Never expose to public networks
   - Use localhost binding only

2. **Access Control**
   - Authorization required for all targets
   - Allowlist-based validation
   - No default credentials

3. **Audit Logging**
   - All actions logged
   - Evidence generated
   - Session tracking

### User Responsibilities

- Verify authorization before testing
- Report security concerns
- Maintain confidentiality
- Follow lab protocols

## Reporting Security Issues

For security issues, contact the project maintainer.

## Updates

This policy is subject to updates as the project evolves.