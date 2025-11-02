## Summary

This PR introduces two Clarity smart contracts that transform subjective design feedback into actionable development tasks. The system eliminates the ambiguity of phrases like "make it pop" by mapping them to concrete design tokens and generating multiple implementation options.

## Motivation

Design teams face a persistent challenge: translating subjective feedback into concrete implementation. Stakeholders use vague terms like "more modern," "needs energy," or "doesn't feel right" without providing specific guidance. This leads to:

- Extended revision cycles
- Miscommunication between designers and stakeholders  
- Project delays and designer burnout
- Wasted development resources

## Changes

### New Contracts

#### 1. taste-to-token-mapper.clar (299 lines)

Maintains a registry of design token profiles and maps subjective "vibe" descriptors to concrete values.

**Key Features:**
- **Taste Profiles**: Complete design token sets with color, spacing, and typography values
- **Vibe Mappings**: Links subjective descriptors to specific profiles with intensity ratings
- **Permission System**: Profile creators can grant edit access to collaborators
- **Usage Analytics**: Tracks how often profiles are applied
- **Profile Management**: Create, update, and deactivate taste profiles

**Core Functions:**
- `register-taste-profile`: Create new design token sets with 16 token parameters
- `create-vibe-mapping`: Connect vibes to profiles with 1-10 intensity scale
- `get-tokens-for-vibe`: Retrieve complete token set from a vibe descriptor
- `update-taste-profile`: Modify existing profiles (with permission checks)
- `grant-edit-permission`: Enable collaborative profile management
- `record-profile-usage`: Track analytics for profile applications

**Data Structures:**
- Taste profiles with color (5), spacing (5), and typography (6) tokens
- Vibe-to-profile lookup with intensity and descriptions
- Permission mapping for collaborative editing
- Usage counters for analytics

#### 2. pixel-nitpicker-pacifier.clar (383 lines)

Generates multiple design variations and manages the decision-making process through voting and selection tracking.

**Key Features:**
- **Option Sets**: Collections of design alternatives for specific decisions
- **Auto-Generation**: Creates A/B/C variations with different intensities
- **Voting System**: Collaborative decision-making with weighted votes
- **Decision History**: Tracks selections with feedback and rationale
- **Flexible Variations**: Manual or automatic option generation

**Core Functions:**
- `create-option-set`: Initialize a new decision with context
- `add-design-option`: Manually add variants with 8 design tokens
- `generate-variations`: Auto-create Conservative/Moderate/Bold options
- `vote-for-option`: Cast weighted votes (1-10 scale)
- `record-selection`: Finalize decision with selected option and feedback
- `reopen-option-set`: Allow modifications to finalized sets

**Data Structures:**
- Option sets with metadata and finalization status
- Design options with 8 token values plus variation intensity
- Vote tracking per user per option
- Decision history with timestamps and feedback

### Configuration

**Clarinet.toml**
- Added taste-to-token-mapper contract entry
- Added pixel-nitpicker-pacifier contract entry
- Configured contract paths and dependencies

## Technical Details

### Contract Architecture

Both contracts follow these design principles:
- **No Cross-Contract Calls**: Each operates independently
- **No Traits**: Direct implementation without abstraction layers
- **Clean Syntax**: Readable, maintainable Clarity code
- **Permission Controls**: Creator-based access with delegation
- **State Management**: Comprehensive data maps for all entities

### Error Handling

**taste-to-token-mapper errors:**
- `u100`: Owner-only operation attempted by non-owner
- `u101`: Requested resource not found
- `u102`: Resource already exists
- `u103`: Invalid input parameter
- `u104`: Unauthorized operation

**pixel-nitpicker-pacifier errors:**
- `u200`: Owner-only operation attempted by non-owner
- `u201`: Requested resource not found
- `u202`: Resource already exists (e.g., duplicate vote)
- `u203`: Invalid input parameter
- `u204`: Unauthorized operation
- `u205`: Maximum options limit reached

### Data Flow

```
User Input (Vibe)
     ↓
taste-to-token-mapper
     ↓
Design Token Values
     ↓
pixel-nitpicker-pacifier
     ↓
Multiple Options (A/B/C)
     ↓
Voting & Selection
     ↓
Final Decision + History
```

## Testing

Both contracts pass `clarinet check` with zero errors. They include:

### Contract Validation
- ✅ Syntax validation
- ✅ Type checking
- ✅ Function signature verification
- ✅ Data structure consistency

### Manual Testing Scenarios

**taste-to-token-mapper:**
1. Register taste profile with complete token set
2. Create vibe mappings ("bold", "minimalist", "energetic")
3. Retrieve tokens for specific vibes
4. Update profiles with permission checks
5. Grant edit permissions to collaborators
6. Track usage analytics

**pixel-nitpicker-pacifier:**
1. Create option set for button redesign
2. Generate automatic A/B/C variations
3. Add manual custom options
4. Cast votes from multiple users
5. Record final selection with feedback
6. Reopen for additional iterations

## Usage Examples

### Example 1: Map "Make it Pop"

```clarity
;; Register a "pop" profile
(contract-call? .taste-to-token-mapper register-taste-profile
  "pop"
  u16776960  ;; bright yellow primary
  u16711680  ;; red secondary
  u65280     ;; lime accent
  u0         ;; black background
  u16777215  ;; white text
  u4 u8 u16 u24 u32  ;; spacing scale
  u14 u16 u20 u28    ;; font sizes
  u700 u150)         ;; bold font, tight line height

;; Map the vibe
(contract-call? .taste-to-token-mapper create-vibe-mapping
  "make-it-pop"
  u1
  u9
  "High contrast, saturated colors, bold typography")
```

### Example 2: Generate Button Options

```clarity
;; Create option set
(contract-call? .pixel-nitpicker-pacifier create-option-set
  "Primary CTA Button Redesign"
  "Stakeholder wants button to feel more premium and trustworthy"
  "button")

;; Auto-generate variations
(contract-call? .pixel-nitpicker-pacifier generate-variations
  u1
  u2196f3  ;; base blue
  u1976d2  ;; darker blue
  u16      ;; base spacing
  u16)     ;; base font size
```

## Performance Considerations

- Profile lookups: O(1) via map-get
- Vote counting: O(1) per vote cast
- Option generation: O(n) where n = number of variations
- No unbounded loops or recursive calls
- All operations have predictable gas costs

## Security Considerations

- **Permission Checks**: All mutation functions verify caller identity
- **Input Validation**: Intensity values bounded (1-10), preventing overflow
- **State Protection**: Finalized sets require explicit reopening
- **No Reentrancy**: No external calls, eliminating reentrancy risks
- **Creator Rights**: Only creators can grant permissions or deactivate

## Future Enhancements

### Short-term
- Add batch operations for efficiency
- Implement profile cloning/forking
- Add option comparison utilities
- Create preset vibe libraries

### Long-term
- Integration with design tool APIs
- Machine learning for vibe-to-token mapping
- Community-driven profile marketplace
- Analytics dashboard with insights
- Multi-signature approvals for enterprise

## Migration & Deployment

### Deployment Order
1. Deploy taste-to-token-mapper first
2. Deploy pixel-nitpicker-pacifier second
3. Seed with common taste profiles
4. Create standard vibe mappings

### Initial Profiles
Recommended starter profiles:
- "minimal": Low saturation, generous spacing, light weights
- "bold": High contrast, tight spacing, heavy weights
- "elegant": Muted tones, balanced spacing, refined typography
- "playful": Vibrant colors, varied spacing, mixed weights

## Documentation

See README.md for:
- Complete system overview
- Architecture diagrams
- Installation instructions
- API reference
- Use case examples
- Contributing guidelines

## Breaking Changes

None - this is the initial implementation.

## Dependencies

- Clarity language (Stacks blockchain)
- Clarinet v2.x for development
- No external contract dependencies

## Checklist

- [x] Contracts pass `clarinet check`
- [x] Both contracts exceed 150 lines
- [x] No cross-contract calls
- [x] No trait implementations
- [x] Clean Clarity syntax
- [x] Comprehensive error handling
- [x] Permission controls implemented
- [x] Usage analytics included
- [x] Voting system functional
- [x] Decision history tracked
- [x] README documentation complete
- [x] Code comments included

## Related Issues

N/A - Initial implementation

## Screenshots/Diagrams

See README.md for architecture diagrams.

---

**Ready for review and deployment to development environment.**
