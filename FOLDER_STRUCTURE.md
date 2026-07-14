# UpStride UI folder structure

```text
lib/
├── models/
├── services/
├── data/
│   └── repositories/
├── widgets/
│   ├── shared/
│   ├── coach/
│   └── kid/
└── screens/
    ├── shared/
    │   ├── auth/
    │   └── training/
    ├── coach/
    │   ├── dashboard/
    │   ├── training/
    │   ├── feedback/
    │   ├── matches/
    │   └── progress/
    └── kid/
        ├── dashboard/
        ├── progress/
        ├── journal/
        ├── badges/
        ├── reflection/
        └── feedback/
```

All internal Dart imports were converted to `package:squash_journey/...` imports so moving files does not break relative paths.
