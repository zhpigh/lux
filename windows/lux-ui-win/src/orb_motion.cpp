#include "lux_motion.hpp"

#include <algorithm>
#include <array>
#include <cmath>

namespace lux {

namespace {
constexpr float kPi = 3.14159265358979323846f;

float lerp(float a, float b, float t) noexcept {
    return a + (b - a) * t;
}

struct OrbKey {
    float p;
    float value;
};

template <size_t N>
float sample_orb_keys(const std::array<OrbKey, N>& keys, float p, const CubicBezier& curve) noexcept {
    const float clamped = std::clamp(p, 0.0f, 1.0f);
    for (size_t i = 0; i + 1 < N; ++i) {
        if (clamped >= keys[i].p && clamped <= keys[i + 1].p) {
            const float span = keys[i + 1].p - keys[i].p;
            const float local_t = span > 1e-6f ? (clamped - keys[i].p) / span : 1.0f;
            return lerp(keys[i].value, keys[i + 1].value, curve.sample(local_t));
        }
    }
    return keys.back().value;
}
} // namespace

// ---------------------------------------------------------------------------
// FloatingOrbMachine (6-state desktop floating assistant orb)
// ---------------------------------------------------------------------------
void FloatingOrbMachine::transition(FloatingOrbState next) noexcept {
    state_ = next;
    state_elapsed_ms_ = 0U;
}

void FloatingOrbMachine::set_audio_level(float normalized_level) noexcept {
    audio_level_ = std::clamp(normalized_level, 0.0f, 1.0f);
}

void FloatingOrbMachine::step(uint32_t dt_ms, bool reduced_motion) noexcept {
    if (state_ == FloatingOrbState::Idle) {
        return; // 0% idle CPU.
    }
    state_elapsed_ms_ += dt_ms;
    if (reduced_motion && (state_ == FloatingOrbState::Wake || state_ == FloatingOrbState::Replying)) {
        state_ = FloatingOrbState::Idle;
        state_elapsed_ms_ = 0U;
        return;
    }
    if (state_ == FloatingOrbState::Wake && state_elapsed_ms_ >= tokens::motion::kOrbWakeDurationMs) {
        state_ = FloatingOrbState::Idle;
        state_elapsed_ms_ = 0U;
    } else if (state_ == FloatingOrbState::Replying && state_elapsed_ms_ >= tokens::motion::kOrbReplyingRingMs) {
        state_ = FloatingOrbState::Idle;
        state_elapsed_ms_ = 0U;
    }
}

bool FloatingOrbMachine::needs_frame() const noexcept {
    return state_ != FloatingOrbState::Idle;
}

FloatingOrbSnapshot FloatingOrbMachine::snapshot(bool reduced_motion) const noexcept {
    FloatingOrbSnapshot s{};
    s.state = state_;
    s.needs_frame = needs_frame() && !reduced_motion;

    switch (state_) {
        case FloatingOrbState::Idle:
            s.orb_scale = hovered_ ? 1.05f : 1.0f;
            s.needs_frame = false;
            break;
        case FloatingOrbState::Wake: {
            const float p = std::clamp(
                static_cast<float>(state_elapsed_ms_) / static_cast<float>(tokens::motion::kOrbWakeDurationMs),
                0.0f, 1.0f);
            const float ps = std::clamp(
                static_cast<float>(state_elapsed_ms_) / static_cast<float>(tokens::motion::kOrbWakeScaleDurationMs),
                0.0f, 1.0f);
            s.orb_scale = reduced_motion ? 1.0f : sample_orb_keys<4>(
                {{{0.0f, 1.0f}, {0.35f, 0.93f}, {0.72f, 1.04f}, {1.0f, 1.0f}}}, ps, curves::kEaseOut);
            s.ripple_scale = reduced_motion ? 1.0f : lerp(1.0f, 1.48f, curves::kEaseOut.sample(p));
            s.ripple_alpha = reduced_motion ? 0.0f : lerp(0.32f, 0.0f, p);
            s.spirit_pose = evaluate_spirit_click(AppBrand::Jvs, state_elapsed_ms_, reduced_motion);
            break;
        }
        case FloatingOrbState::Listening: {
            const float phase = static_cast<float>(state_elapsed_ms_ % 1200U) / 1200.0f;
            s.ring_alpha = 1.0f;
            s.mark_offset_y = reduced_motion ? 0.0f : 1.5f * std::sin(2.0f * kPi * phase);
            const float amp = 5.0f + 9.0f * audio_level_;
            s.audio_bars = {
                std::clamp(amp * (0.70f + 0.30f * std::fabs(std::sin(2.0f * kPi * phase))), 5.0f, 14.0f),
                std::clamp(amp * (0.85f + 0.15f * std::fabs(std::cos(2.0f * kPi * phase))), 5.0f, 14.0f),
                std::clamp(amp * (0.65f + 0.35f * std::fabs(std::sin(2.0f * kPi * phase + 1.1f))), 5.0f, 14.0f),
            };
            break;
        }
        case FloatingOrbState::Working: {
            const float arc_phase = static_cast<float>(state_elapsed_ms_ % 1600U) / 1600.0f;
            const float breath_phase = static_cast<float>(state_elapsed_ms_ % 1800U) / 1800.0f;
            s.arc_rotation_deg = reduced_motion ? 0.0f : arc_phase * 360.0f;
            s.mark_opacity = reduced_motion ? 1.0f : (0.93f + 0.07f * std::cos(2.0f * kPi * breath_phase));
            break;
        }
        case FloatingOrbState::Replying: {
            const float pr = std::clamp(
                static_cast<float>(state_elapsed_ms_) / static_cast<float>(tokens::motion::kOrbReplyingRingMs),
                0.0f, 1.0f);
            const float pn = std::clamp(
                static_cast<float>(state_elapsed_ms_) / static_cast<float>(tokens::motion::kOrbReplyingNodMs),
                0.0f, 1.0f);
            s.ring_alpha = reduced_motion ? 0.0f : std::sin(kPi * pr);
            s.spirit_pose.primary.rotate_deg = reduced_motion ? 0.0f : sample_orb_keys<3>(
                {{{0.0f, 0.0f}, {0.45f, 3.5f}, {1.0f, 0.0f}}}, pn, curves::kEaseOut);
            s.spirit_pose.is_static_rest = reduced_motion;
            break;
        }
        case FloatingOrbState::NeedsApproval: {
            const float phase = static_cast<float>(state_elapsed_ms_ % tokens::motion::kOrbApprovalPulseMs) /
                                static_cast<float>(tokens::motion::kOrbApprovalPulseMs);
            s.approval_dot_alpha = reduced_motion ? 1.0f : (0.775f + 0.225f * std::cos(2.0f * kPi * phase));
            break;
        }
    }
    return s;
}

} // namespace lux
