import Foundation
import SwiftUI

// MARK: - Theme Colors

struct ThemeColor: Identifiable {
    let id = UUID()
    let name: String
    let color: Color
}

let themeColors: [ThemeColor] = [
    ThemeColor(name: "Lavender", color: Color(red: 0.56, green: 0.49, blue: 0.98)),
    ThemeColor(name: "Ocean", color: Color(red: 0.42, green: 0.55, blue: 0.95)),
    ThemeColor(name: "Teal", color: Color(red: 0.40, green: 0.82, blue: 0.72)),
    ThemeColor(name: "Peach", color: Color(red: 0.95, green: 0.72, blue: 0.56)),
    ThemeColor(name: "Rose", color: Color(red: 0.85, green: 0.50, blue: 0.62)),
    ThemeColor(name: "Gold", color: Color(red: 0.90, green: 0.78, blue: 0.45))
]

// MARK: - Yoga Poses Data

let yogaPoses: [YogaPose] = [
    YogaPose(
        name: "Shavasana",
        sanskritName: "शवासन",
        icon: "figure.mind.and.body",
        imageName: "Shavasana",
        duration: "5–10 min",
        description: "The Corpse Pose is a deeply restorative posture that calms the nervous system and prepares the body for sleep. It involves lying flat on your back with arms relaxed at your sides.",
        steps: [
            "Lie flat on your back on a comfortable surface",
            "Spread your legs slightly apart, toes falling outward",
            "Place arms alongside your body, palms facing up",
            "Close your eyes and relax every muscle",
            "Breathe naturally and deeply for 5–10 minutes",
            "Focus on releasing tension from head to toe"
        ],
        benefits: [
            "Reduces blood pressure and anxiety",
            "Calms the central nervous system",
            "Reduces headache and fatigue",
            "Promotes deep relaxation before sleep"
        ]
    ),
    YogaPose(
        name: "Viparita Karani",
        sanskritName: "विपरीत करणी",
        icon: "figure.flexibility",
        imageName: "⁠Viparita_Karani",
        duration: "5–15 min",
        description: "Legs-Up-The-Wall Pose is a gentle inversion that promotes blood circulation, reduces leg tension, and triggers the parasympathetic nervous system to induce calm.",
        steps: [
            "Sit sideways next to a wall",
            "Swing your legs up the wall as you lie back",
            "Scoot your hips as close to the wall as comfortable",
            "Extend arms out to the sides, palms up",
            "Close your eyes and breathe deeply",
            "Hold for 5–15 minutes"
        ],
        benefits: [
            "Relieves tired legs and feet",
            "Gently stretches hamstrings",
            "Calms the mind and reduces anxiety",
            "Helps regulate blood flow for better sleep"
        ]
    ),
    YogaPose(
        name: "Balasana",
        sanskritName: "बालासन",
        icon: "figure.cooldown",
        imageName: "Balasana",
        duration: "3–5 min",
        description: "Child's Pose is a gentle resting posture that stretches the back, hips, and thighs while promoting a sense of security and calm, making it ideal for pre-sleep relaxation.",
        steps: [
            "Kneel on the floor with big toes touching",
            "Sit back on your heels",
            "Separate knees about hip-width apart",
            "Fold forward, extending arms in front of you",
            "Rest your forehead on the floor",
            "Breathe deeply and hold for 3–5 minutes"
        ],
        benefits: [
            "Gently stretches hips, thighs, and ankles",
            "Relieves back and neck tension",
            "Calms the brain and reduces stress",
            "Helps relieve fatigue and promotes sleep"
        ]
    ),
    YogaPose(
        name: "Supta Matsyendrasana",
        sanskritName: "सुप्त मत्स्येन्द्रासन",
        icon: "figure.roll",
        imageName: "Supta Matsyendrasana",
        duration: "3–5 min per side",
        description: "Supine Spinal Twist releases tension in the spine, stretches the glutes and chest, and stimulates digestive organs, helping the body unwind before sleep.",
        steps: [
            "Lie on your back with arms extended to the sides",
            "Draw your right knee toward your chest",
            "Cross it over to the left side of your body",
            "Turn your head to look to the right",
            "Keep both shoulders on the floor",
            "Hold for 3–5 minutes, then switch sides"
        ],
        benefits: [
            "Stretches the spine, hips, and shoulders",
            "Stimulates digestion and detoxification",
            "Releases deep tension in the lower back",
            "Promotes full-body relaxation before sleep"
        ]
    )
]

// MARK: - Herbs Data

let herbsData: [Herb] = [
    Herb(
        name: "Valerian Root",
        scientificName: "Valeriana officinalis",
        icon: "leaf.fill",
        imageName: "Image",
        description: "Valerian root has been used for centuries as a natural sleep aid. It contains compounds that interact with GABA receptors in the brain, promoting relaxation and reducing the time it takes to fall asleep.",
        usage: "Take as a tea (1–2 teaspoons of dried root in hot water) or as a supplement (300–600mg), 30 minutes to 2 hours before bedtime. Use for at least 2 weeks for best results.",
        precautions: "May cause morning drowsiness in some people. Avoid combining with other sedatives or alcohol. Consult a doctor if pregnant or nursing."
    ),
    Herb(
        name: "Ashwagandha",
        scientificName: "Withania somnifera",
        icon: "leaf.circle.fill",
        imageName: "Image 1",
        description: "Ashwagandha is an adaptogenic herb that helps the body manage stress. Its active compound, triethylene glycol, has been shown to promote non-REM sleep and improve overall sleep quality.",
        usage: "Take 250–600mg of root extract daily, or drink as a warm milk preparation (moon milk) before bed. Best used consistently for several weeks.",
        precautions: "Generally well-tolerated. May interact with thyroid medications and immunosuppressants. Start with lower doses. Consult a doctor if on medication."
    ),
    Herb(
        name: "Chamomile",
        scientificName: "Matricaria chamomilla",
        icon: "cup.and.saucer.fill",
        imageName: "Image 2",
        description: "Chamomile is one of the most widely used herbal remedies for sleep. The flavonoid apigenin binds to benzodiazepine receptors in the brain, producing a mild sedative effect.",
        usage: "Steep 1–2 chamomile tea bags or 2–3 tablespoons of dried flowers in hot water for 5 minutes. Drink 30–45 minutes before bedtime for best effect.",
        precautions: "Avoid if allergic to plants in the daisy family (ragweed, chrysanthemums). May interact with blood-thinning medications."
    )
]

// MARK: - Research Articles Data

let researchArticles: [ResearchArticle] = [
    ResearchArticle(
        title: "Sleep Duration and All-Cause Mortality",
        source: "Journal of Sleep Research",
        year: "2023",
        summary: "A comprehensive meta-analysis of 40 studies involving over 2 million participants found that adults sleeping less than 6 hours per night had a 12% increased risk of all-cause mortality compared to those sleeping 7–8 hours.",
        keyFindings: [
            "Optimal sleep duration is 7–8 hours for adults",
            "Both short and long sleep are associated with health risks",
            "Consistent sleep timing is as important as duration",
            "Effects are dose-dependent — more deviation = higher risk"
        ]
    ),
    ResearchArticle(
        title: "Caffeine and Sleep: A Systematic Review",
        source: "Sleep Medicine Reviews",
        year: "2023",
        summary: "This systematic review of 24 clinical trials demonstrated that caffeine consumed up to 6 hours before bedtime significantly reduces total sleep time by an average of 45 minutes and increases sleep onset latency.",
        keyFindings: [
            "Caffeine has a half-life of 5–6 hours in the body",
            "Even moderate intake (200mg) affects sleep quality",
            "Individual sensitivity varies based on genetics",
            "A 6-hour pre-bedtime cutoff is recommended minimum"
        ]
    ),
    ResearchArticle(
        title: "Mindfulness Meditation and Insomnia",
        source: "JAMA Internal Medicine",
        year: "2022",
        summary: "A randomized clinical trial with 49 adults showed that a structured mindfulness meditation program significantly improved sleep quality in older adults with moderate sleep disturbances, comparable to sleep hygiene education.",
        keyFindings: [
            "Meditation reduces pre-sleep cognitive arousal",
            "6-week programs showed significant improvement",
            "Benefits are sustained long-term with regular practice",
            "Effective for both primary and secondary insomnia"
        ]
    ),
    ResearchArticle(
        title: "Blue Light Exposure and Melatonin Suppression",
        source: "Proceedings of the National Academy of Sciences",
        year: "2022",
        summary: "Research demonstrated that evening exposure to blue light from electronic devices suppresses melatonin production by up to 55% and delays circadian rhythm by approximately 1.5 hours, significantly impairing sleep onset.",
        keyFindings: [
            "Blue light (446–477nm) is most disruptive to melatonin",
            "2 hours of screen time before bed halves melatonin levels",
            "Night mode on devices reduces but doesn't eliminate the effect",
            "Amber-tinted glasses can filter 65% of blue light"
        ]
    ),
    ResearchArticle(
        title: "Yoga and Sleep Quality in Adults",
        source: "Journal of Clinical Sleep Medicine",
        year: "2023",
        summary: "A meta-analysis of 19 randomized controlled trials including 1,832 participants found that regular yoga practice significantly improves subjective sleep quality, reduces insomnia severity, and decreases sleep medication use.",
        keyFindings: [
            "Gentle yoga before bed reduces cortisol levels by 15%",
            "Consistent practice (3x/week) shows best results",
            "Breathing exercises are most effective component",
            "Benefits observed across all age groups"
        ]
    )
]

// MARK: - Motivational Quotes

let sleepQuotes: [String] = [
    "Sleep is the best meditation.",
    "A good laugh and a long sleep are the best cures in the doctor's book.",
    "Your future depends on your dreams, so go to sleep.",
    "Sleep is the golden chain that ties health and our bodies together.",
    "The night is the mother of thoughts.",
    "Happiness consists of getting enough sleep.",
    "A well-spent day brings happy sleep.",
    "Rest when you're weary. Refresh and renew yourself."
]
