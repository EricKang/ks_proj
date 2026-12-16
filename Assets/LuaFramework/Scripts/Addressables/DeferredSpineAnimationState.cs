using System;
using System.Collections.Generic;

namespace Spine {
    // Retains the AnimationState object while its asset is loading. No skeleton,
    // atlas, material or texture is created to record playback intent.
    public partial class AnimationState {
        public bool IsDeferredLoading { get; private set; }
        public bool HasDeferredAnimationCommands { get; private set; }
        private readonly Dictionary<TrackEntry, float> deferredDelays = new Dictionary<TrackEntry, float>();

        public void BeginDeferredLoading() {
            IsDeferredLoading = true;
            HasDeferredAnimationCommands = false;
        }

        private TrackEntry SetDeferredAnimation(int trackIndex, string name, bool loop, bool append, float delay) {
            if (trackIndex < 0) throw new ArgumentOutOfRangeException("trackIndex");
            if (name == null) throw new ArgumentNullException("name");
            HasDeferredAnimationCommands = true;
            var previous = ExpandToIndex(trackIndex);
            var animation = new Animation(name, new ExposedList<Timeline>(), 0);
            var entry = NewTrackEntry(trackIndex, animation, loop, null);
            if (append && previous != null) {
                while (previous.next != null) previous = previous.next;
                previous.next = entry;
                entry.delay = delay;
                deferredDelays[entry] = delay;
            } else {
                // Latest SetAnimation replaces the old request, including its queue.
                tracks.Items[trackIndex] = entry;
            }
            return entry;
        }

        public void CompleteDeferredLoading(AnimationStateData loadedData) {
            if (!IsDeferredLoading) throw new InvalidOperationException("Animation state is already loaded.");
            if (loadedData == null) throw new ArgumentNullException("loadedData");
            // Validate before changing the existing state or firing animation events.
            for (int i = 0; i < tracks.Count; i++)
                for (var entry = tracks.Items[i]; entry != null; entry = entry.next)
                    if (entry.animation.Name != EmptyAnimation.Name && loadedData.SkeletonData.FindAnimation(entry.animation.Name) == null)
                        throw new ArgumentException("Animation not found: " + entry.animation.Name);
            data = loadedData;
            for (int i = 0; i < tracks.Count; i++) {
                TrackEntry previous = null;
                for (var entry = tracks.Items[i]; entry != null; entry = entry.next) {
                    entry.animation = entry.animation.Name == EmptyAnimation.Name ? EmptyAnimation : data.SkeletonData.FindAnimation(entry.animation.Name);
                    entry.animationStart = 0;
                    entry.animationEnd = entry.animation.Duration;
                    entry.mixDuration = previous == null ? 0 : data.GetMix(previous.animation, entry.animation);
                    float delay;
                    if (previous != null && deferredDelays.TryGetValue(entry, out delay)) {
                        if (delay <= 0) delay += previous.animation.Duration - entry.mixDuration;
                        entry.delay = delay;
                    }
                    previous = entry;
                }
            }
            deferredDelays.Clear();
            IsDeferredLoading = false;
            animationsChanged = true;
            for (int i = 0; i < tracks.Count; i++)
                if (tracks.Items[i] != null) queue.Start(tracks.Items[i]);
            queue.Drain();
        }
    }
}