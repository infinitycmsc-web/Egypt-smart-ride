import { useState } from 'react';

type Section = 'drivers' | 'rides' | 'pricing' | 'reports';

const sections: { id: Section; label: string; note: string }[] = [
  { id: 'drivers', label: 'السائقون', note: 'مراجعة المستندات واعتماد الحسابات' },
  { id: 'rides', label: 'الرحلات', note: 'متابعة الرحلات الجارية والشكاوى' },
  { id: 'pricing', label: 'التسعير والمناطق', note: 'التعريفة والحد الأدنى والعمولة' },
  { id: 'reports', label: 'التقارير', note: 'تقارير تشغيلية ومالية وسجل تدقيق' },
];

export default function App(): JSX.Element {
  const [active, setActive] = useState<Section>('drivers');
  const current = sections.find((section) => section.id === active);

  return (
    <div className="layout">
      <aside className="sidebar">
        <h1>لوحة الإدارة</h1>
        <nav>
          {sections.map((section) => (
            <button
              key={section.id}
              className={section.id === active ? 'active' : undefined}
              onClick={() => setActive(section.id)}
            >
              {section.label}
            </button>
          ))}
        </nav>
      </aside>
      <main className="content">
        <h2>{current?.label}</h2>
        <p className="note">{current?.note}</p>
        <div className="card">
          <p>هذه الشاشة قيد البناء. تُوصل بالخدمة في المراحل التالية.</p>
          <p className="muted">
            كل الأسعار بالجنيه المصري (ج.م)، وقيم التعريفة تُضبط من هنا وليست ثوابت
            في التطبيق.
          </p>
        </div>
      </main>
    </div>
  );
}
