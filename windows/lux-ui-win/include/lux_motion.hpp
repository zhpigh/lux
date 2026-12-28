#pragma once
// Clean-room MIT / Apache-2.0 — Pure C++20 Motion, Spring Physics, Spirit Click
// Micro-Motion (360-420ms) & Desktop Floating Orb 6-State Machine.

#include "lux_tokens.hpp"

#include <array>
#include <cstdint>

namespace lux {

struct CubicBezier {
    float x1 = 0.2f;
    float y1 = 0.8f;
    float x2 = 0.2f;
    float y2 = 1.0f;

    float sample(float t) const noexcept;
};

namespace curves {
inline constexpr CubicBezier kEaseOut{0.2f, 0.8f, 0.2f, 1.0f};
inline constexpr CubicBezier kEaseIn{0.4f, 0.0f, 1.0f, 1.0f};
inline constexpr CubicBezier kEaseInOut{0.4f, 0.0f, 0.2f, 1.0f};
inline constexpr CubicBezier kSpiritClick{0.22f, 1.0f, 0.36f, 1.0f};
inline constexpr CubicBezier kMirrorSnap{0.2f, 0.9f, 0.25f, 1.0f};
} // namespace curves

/// Critically damped spring (stiffness=420, damping=34, mass=0.9).
struct SpringConfig {
    float stiffness = tokens::motion::kSpringStiffness;
    float damping = tokens::motion::kSpringDamping;
    float mass = tokens::motion::kSpringMass;
    float rest_epsilon = 0.0005f;
};

class SpringState {
public:
    explicit SpringState(float initial = 0.0f, SpringConfig cfg = {}) noexcept;

    void set_target(float target) noexcept;
    void snap(float value) noexcept;
    float step(float dt_sec, bool reduced_motion = false) noexcept;

    float value() const noexcept { return value_; }
    float velocity() const noexcept { return velocity_; }
    float target() const noexcept { return target_; }
    bool is_settled() const noexcept { return settled_; }

private:
    SpringConfig cfg_;
    float value_ = 0.0f;
    float velocity_ = 0.0f;
    float target_ = 0.0f;
    bool settled_ = true;
};

struct LayerTransform {
    float pivot_x = 256.0f;
    float pivot_y = 256.0f;
    float rotate_deg = 0.0f;
    float translate_x = 0.0f;
    float translate_y = 0.0f;
    float scale_x = 1.0f;
    float scale_y = 1.0f;
    float opacity = 1.0f;
};

struct SpiritClickPose {
    LayerTransform primary{};
    LayerTransform secondary{};
    bool is_static_rest = true;
};

/// Returns canonical duration (360-420ms) for each sovereign spirit click micro-motion.
uint32_t spirit_click_duration_ms(AppBrand brand) noexcept;

/// Evaluates exact 512x512 viewBox layered keyframe pose at `elapsed_ms`.
/// At `0ms` and `>= duration_ms` (or `reduced_motion == true`), guarantees exact static rest.
SpiritClickPose evaluate_spirit_click(
    AppBrand brand,
    uint32_t elapsed_ms,
    bool reduced_motion = false) noexcept;

/// Pre-samples 10 frames for Windows taskbar/tray `WM_SETICON` animation playback.
std::array<SpiritClickPose, tokens::motion::kSpiritWinIconFrames>
sample_spirit_win_icon_frames(AppBrand brand, bool reduced_motion = false) noexcept;

/// Throttled click-motion controller (1.2s throttle, single shot, 0% idle CPU).
class SpiritClickController {
public:
    explicit SpiritClickController(AppBrand brand) noexcept;

    bool trigger(uint64_t now_ms, bool reduced_motion = false) noexcept;
    SpiritClickPose advance(uint64_t now_ms, bool reduced_motion = false) noexcept;
    bool is_animating() const noexcept { return active_; }
    uint32_t current_win_frame_index(uint64_t now_ms) const noexcept;

private:
    AppBrand brand_;
    bool active_ = false;
    uint64_t start_ms_ = 0;
    uint64_t last_trigger_ms_ = 0;
    bool has_triggered_ = false;
};

enum class FloatingOrbState : uint8_t {
    Idle = 0,
    Wake = 1,
    Listening = 2,
    Working = 3,
    Replying = 4,
    NeedsApproval = 5,
};

struct FloatingOrbSnapshot {
    FloatingOrbState state = FloatingOrbState::Idle;
    float orb_scale = 1.0f;
    float ripple_scale = 1.0f;
    float ripple_alpha = 0.0f;
    float ring_alpha = 0.0f;
    float arc_rotation_deg = 0.0f;
    float mark_opacity = 1.0f;
    float mark_offset_y = 0.0f;
    float approval_dot_alpha = 0.0f;
    std::array<float, 3> audio_bars{5.0f, 5.0f, 5.0f};
    SpiritClickPose spirit_pose{};
    bool needs_frame = false; // MUST be false in Idle (0% idle CPU/GPU).
};

/// 6-state desktop floating assistant orb state machine (`jvs-motion-orb-dynamic-island.md`).
class FloatingOrbMachine {
public:
    FloatingOrbMachine() noexcept = default;

    void transition(FloatingOrbState next) noexcept;
    void set_hovered(bool hovered) noexcept { hovered_ = hovered; }
    void set_audio_level(float normalized_level) noexcept;
    void step(uint32_t dt_ms, bool reduced_motion = false) noexcept;

    FloatingOrbState state() const noexcept { return state_; }
    bool needs_frame() const noexcept;
    FloatingOrbSnapshot snapshot(bool reduced_motion = false) const noexcept;

private:
    FloatingOrbState state_ = FloatingOrbState::Idle;
    uint32_t state_elapsed_ms_ = 0;
    bool hovered_ = false;
    float audio_level_ = 0.0f;
};

} // namespace lux
