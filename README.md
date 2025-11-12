# Mental Health Crisis Intervention Network Smart Contract

A decentralized platform built on the Stacks blockchain for connecting individuals in crisis with verified mental health counselors. This smart contract ensures privacy, transparency, and accountability in mental health crisis intervention.

## 🎯 Overview

This Clarity smart contract provides a comprehensive system for:
- Counselor registration and verification
- Crisis intervention session management
- Anonymous support options
- Emergency contact management
- Session ratings and feedback
- Platform analytics and monitoring

## 🏗️ Architecture

### Core Components

#### 1. **Counselor Management**
- Registration with credentials (name, specialization, license number)
- Admin verification system
- Availability status tracking
- Performance ratings (0-100 scale)
- Hourly rate configuration

#### 2. **Session Management**
- Four crisis severity levels:
  - `severity-low (1)` - Non-urgent support
  - `severity-medium (2)` - Moderate concern
  - `severity-high (3)` - Serious situation
  - `severity-critical (4)` - Emergency intervention
  
- Session lifecycle:
  - `status-pending (1)` - Awaiting counselor acceptance
  - `status-active (2)` - Currently in progress
  - `status-completed (3)` - Successfully finished
  - `status-cancelled (4)` - Terminated early

#### 3. **Privacy Features**
- Anonymous session support
- Encrypted session notes (hash references)
- Client identity protection
- HIPAA-compliant data handling approach

## 📋 Key Functions

### Public Functions

#### Counselor Functions

```clarity
(register-counselor name specialization license-number hourly-rate)
```
Register as a mental health counselor. Requires admin verification before accepting sessions.

```clarity
(update-counselor-profile name specialization hourly-rate availability)
```
Update counselor information and availability status.

```clarity
(start-session session-id)
```
Begin an assigned crisis intervention session.

```clarity
(complete-session session-id notes-hash recommendations follow-up-required)
```
Complete a session with encrypted notes and recommendations.

#### Client Functions

```clarity
(create-session counselor severity anonymous)
```
Request a crisis intervention session with a verified counselor.

```clarity
(rate-session session-id rating feedback)
```
Rate a completed session (1-5 stars) and provide feedback.

```clarity
(set-emergency-contact contact-name phone relationship notify-on-crisis)
```
Configure emergency contact information for crisis situations.

```clarity
(cancel-session session-id)
```
Cancel a pending or active session (available to both client and counselor).

### Admin Functions

```clarity
(verify-counselor counselor)
```
Verify a counselor's credentials (contract owner only).

```clarity
(deactivate-counselor counselor)
```
Deactivate a counselor account (contract owner only).

```clarity
(update-emergency-hotline new-hotline)
```
Update the emergency crisis hotline reference (default: "988").

```clarity
(update-platform-fee new-fee)
```
Adjust platform fee percentage (max 20%).

```clarity
(initialize-stats)
```
One-time initialization of platform statistics.

### Read-Only Functions

```clarity
(get-counselor counselor)
(get-session session-id)
(get-session-notes session-id)
(get-session-rating session-id)
(get-emergency-contact client)
(get-client-sessions client)
(get-counselor-sessions counselor)
(get-emergency-hotline)
(get-platform-stats stat-name)
(is-counselor-available counselor)
```

## 🔒 Security Features

### Input Validation
- All string inputs validated for length (non-empty, within limits)
- Severity levels restricted to valid range (1-4)
- Ratings restricted to 1-5 scale
- Hourly rates must be greater than zero

### Access Control
- Counselor-only functions (start/complete sessions)
- Client-only functions (create/rate sessions)
- Admin-only functions (verify/deactivate counselors)
- Session participants can cancel their sessions

### Data Integrity
- Counselors must be verified before accepting sessions
- Sessions follow strict state transitions
- Cannot rate incomplete sessions
- Cannot modify completed sessions

## 📊 Platform Statistics

The contract tracks:
- `total-counselors` - Number of registered counselors
- `total-sessions` - Total sessions created
- `completed-sessions` - Successfully finished sessions
- `critical-sessions` - Emergency intervention sessions

## 🚀 Getting Started

### Deployment

1. Deploy the contract to Stacks blockchain
2. Initialize platform statistics:
   ```clarity
   (contract-call? .mental-health-network initialize-stats)
   ```

### For Counselors

1. Register as a counselor:
   ```clarity
   (contract-call? .mental-health-network register-counselor 
     u"Dr. Jane Smith" 
     u"Crisis Intervention, PTSD, Anxiety" 
     u"LIC-12345" 
     u100)
   ```

2. Wait for admin verification
3. Update availability as needed
4. Accept and manage sessions

### For Clients

1. Find available counselors:
   ```clarity
   (contract-call? .mental-health-network is-counselor-available counselor-address)
   ```

2. Create a session:
   ```clarity
   (contract-call? .mental-health-network create-session 
     counselor-address 
     u3 
     true)
   ```

3. After completion, rate the session:
   ```clarity
   (contract-call? .mental-health-network rate-session 
     session-id 
     u5 
     u"Very helpful and supportive")
   ```

## ⚠️ Error Codes

| Code | Constant | Description |
|------|----------|-------------|
| 100 | `err-owner-only` | Function restricted to contract owner |
| 101 | `err-not-found` | Resource not found |
| 102 | `err-unauthorized` | Unauthorized access attempt |
| 103 | `err-already-exists` | Resource already exists |
| 104 | `err-invalid-status` | Invalid status transition |
| 105 | `err-inactive-counselor` | Counselor account inactive |
| 106 | `err-session-closed` | Session already completed |
| 107 | `err-invalid-rating` | Rating out of valid range |
| 108 | `err-insufficient-funds` | Invalid payment amount |
| 109 | `err-invalid-severity` | Invalid severity level |
| 110 | `err-counselor-unavailable` | Counselor not available |
| 111 | `err-invalid-input` | Invalid input data |
| 112 | `err-empty-string` | Required field is empty |

## 🔐 Privacy Considerations

- **Anonymous Sessions**: Clients can opt for anonymous sessions
- **Encrypted Notes**: Session notes stored as hash references only
- **No Personal Data**: Minimal personal information stored on-chain
- **Emergency Contacts**: Optional, client-controlled

## 📈 Counselor Rating System

- Ratings scale: 1-5 stars
- Converted to 0-100 scale internally (rating × 20)
- Running average calculation
- Rating count tracked for transparency

## 🆘 Emergency Features

- Emergency hotline reference (default: 988 - US Crisis Hotline)
- Emergency contact storage
- Critical severity level tracking
- Follow-up requirement flags

## 🔄 Session Workflow

1. **Client** creates session request → `status-pending`
2. **Counselor** starts session → `status-active`
3. **Counselor** completes with notes → `status-completed`
4. **Client** rates session → feedback stored
5. **System** updates counselor rating

## 🛠️ Development

### Prerequisites
- Clarity CLI
- Stacks blockchain node
- Understanding of mental health crisis intervention protocols

### Testing
Ensure to test:
- All state transitions
- Access control mechanisms
- Input validation
- Edge cases (cancelled sessions, unavailable counselors)

## 📝 License

This smart contract is provided as-is for mental health crisis intervention purposes. Ensure compliance with local healthcare regulations and privacy laws (HIPAA, GDPR, etc.) when deploying.

## ⚕️ Disclaimer

This smart contract facilitates connections between clients and counselors but does not provide medical advice. Always contact local emergency services (911 in US) for immediate life-threatening situations.

**Emergency Resources:**
- US: 988 Suicide & Crisis Lifeline
- International: [findahelpline.com](https://findahelpline.com)

