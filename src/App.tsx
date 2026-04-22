/**
 * @license
 * SPDX-License-Identifier: Apache-2.0
 */

import React, { useState, useMemo } from 'react';
import { 
  Home, 
  Wallet, 
  BookOpen, 
  Bell, 
  Plus, 
  Search, 
  BellRing, 
  ChevronRight, 
  MoreHorizontal, 
  Utensils, 
  Stethoscope, 
  ShoppingBag, 
  Sparkles,
  ArrowLeft,
  Share2,
  TrendingUp,
  Activity,
  History,
  CheckCircle2,
  Calendar as CalendarIcon,
  MapPin,
  Camera,
  Edit3,
  Trash2
} from 'lucide-react';
import { motion, AnimatePresence } from 'motion/react';

// --- Types ---

type Screen = 'home' | 'ledger' | 'diary' | 'reminders' | 'detail';

interface Pet {
  id: string;
  name: string;
  breed: string;
  avatar: string;
  birthday: string;
  arrivalDate: string;
  gender: 'male' | 'female';
  weight: number;
  isNeutered: boolean;
  medicalHistory: string;
  description: string;
}

interface Expense {
  id: string;
  petId: string;
  category: 'food' | 'medical' | 'supplies' | 'service' | 'other';
  amount: number;
  title: string;
  date: string;
  time: string;
}

interface DiaryEntry {
  id: string;
  petId: string;
  content: string;
  images: string[];
  location: string;
  date: string;
  time: string;
}

interface Reminder {
  id: string;
  petId: string;
  title: string;
  type: 'vaccine' | 'deworm' | 'bath' | 'birthday' | 'other';
  date: string;
  time: string;
  isCompleted: boolean;
  priority: 'low' | 'medium' | 'high';
}

// --- Mock Data ---

const MOCK_PETS: Pet[] = [
  {
    id: '1',
    name: '豆豆',
    breed: '金毛寻回犬',
    avatar: 'https://images.unsplash.com/photo-1552053831-71594a27632d?auto=format&fit=crop&q=80&w=300',
    birthday: '2021-05-12',
    arrivalDate: '2021-07-15',
    gender: 'male',
    weight: 28.5,
    isNeutered: true,
    medicalHistory: '无重大病史',
    description: '布丁体质良好，每年按时接种联苗。曾于 2023 年 5 月因轻微皮肤过敏就医，现已痊愈。日常饮食以高蛋白粮为主，食欲旺盛，精神状态极佳。'
  },
  {
    id: '2',
    name: '米卡',
    breed: '英短蓝猫',
    avatar: 'https://images.unsplash.com/photo-1514888286974-6c03e2ca1dba?auto=format&fit=crop&q=80&w=300',
    birthday: '2022-08-20',
    arrivalDate: '2022-10-10',
    gender: 'female',
    weight: 4.2,
    isNeutered: true,
    medicalHistory: '无重大病史',
    description: '米卡是一只非常文静的猫咪，喜欢在窗台晒太阳。'
  },
  {
    id: '3',
    name: '雪球',
    breed: '博美犬',
    avatar: 'https://images.unsplash.com/photo-1583511655857-d19b40a7a54e?auto=format&fit=crop&q=80&w=300',
    birthday: '2023-11-05',
    arrivalDate: '2024-01-20',
    gender: 'male',
    weight: 3.1,
    isNeutered: false,
    medicalHistory: '无重大病史',
    description: '雪球精力旺盛，最喜欢玩球类玩具。'
  }
];

const MOCK_EXPENSES: Expense[] = [
  { id: 'e1', petId: '1', category: 'food', amount: 458, title: '进口天然粮 - 5kg', date: '2024-06-20', time: '14:30' },
  { id: 'e2', petId: '2', category: 'service', amount: 180, title: '全套美容护理', date: '2024-06-20', time: '11:15' },
  { id: 'e3', petId: '1', category: 'medical', amount: 320, title: '年度疫苗接种', date: '2024-06-19', time: '16:45' },
];

const MOCK_DIARY: DiaryEntry[] = [
  {
    id: 'd1',
    petId: '1',
    content: '今天带糯米去森林公园撒欢了！这是它今年第一次看到这么大的草坪，开心地跑得耳朵都飞起来了。春天真的来了。🌻',
    images: [
      'https://images.unsplash.com/photo-1537151608828-ea2b11777ee8?auto=format&fit=crop&q=80&w=400',
      'https://images.unsplash.com/photo-1548199973-03cce0bbc87b?auto=format&fit=crop&q=80&w=400',
      'https://images.unsplash.com/photo-1516734212186-a967f81ad0d7?auto=format&fit=crop&q=80&w=400'
    ],
    location: '上海市 · 滨江森林公园',
    date: '2024-06-20',
    time: '14:30'
  },
  {
    id: 'd2',
    petId: '2',
    content: '芝麻最近爱上了这个纸箱子，不管买什么玩具，它最后都只想钻进快递箱。这就是所谓的猫性吗？📦',
    images: ['https://images.unsplash.com/photo-1519052537078-e6302a4968d4?auto=format&fit=crop&q=80&w=600'],
    location: '家中',
    date: '2024-06-19',
    time: '21:15'
  }
];

const MOCK_REMINDERS: Reminder[] = [
  { id: 'r1', petId: '1', title: '服用驱虫药', type: 'deworm', date: '2024-06-20', time: '09:30', isCompleted: false, priority: 'high' },
  { id: 'r2', petId: '2', title: '晚餐 - 营养餐', type: 'other', date: '2024-06-20', time: '18:00', isCompleted: false, priority: 'medium' },
  { id: 'r3', petId: '3', title: '晨间散步', type: 'other', date: '2024-06-20', time: '07:15', isCompleted: true, priority: 'low' },
];

// --- Components ---

const BottomNav = ({ current, setScreen }: { current: Screen, setScreen: (s: Screen) => void }) => {
  const items = [
    { id: 'home', label: '首页', icon: Home },
    { id: 'ledger', label: '账本', icon: Wallet },
    { id: 'diary', label: '日记', icon: BookOpen },
    { id: 'reminders', label: '提醒', icon: Bell },
  ];

  return (
    <nav className="fixed bottom-0 left-0 right-0 glass z-50 rounded-t-xl shadow-[0_-4px_40px_rgba(165,214,167,0.1)] px-6 pb-8 pt-3">
      <div className="max-w-lg mx-auto flex justify-between items-center">
        {items.map((item) => {
          const Icon = item.icon;
          const isActive = current === item.id || (current === 'detail' && item.id === 'home');
          return (
            <button
              key={item.id}
              onClick={() => setScreen(item.id as Screen)}
              className={`flex flex-col items-center justify-center px-4 py-2 rounded-full transition-all duration-300 ${
                isActive ? 'bg-primary-container text-primary' : 'text-on-surface-variant hover:text-primary'
              }`}
            >
              <Icon size={24} strokeWidth={isActive ? 2.5 : 2} />
              <span className="text-[10px] font-semibold mt-1">{item.label}</span>
            </button>
          );
        })}
      </div>
    </nav>
  );
};

const Header = ({ title, showSearch = true }: { title?: string, showSearch?: boolean }) => (
  <header className="fixed top-0 left-0 right-0 glass z-50 h-16 px-6">
    <div className="max-w-lg mx-auto h-full flex justify-between items-center">
      <div className="flex items-center gap-3">
        <div className="w-10 h-10 rounded-full overflow-hidden bg-surface-container-high">
          <img src="https://images.unsplash.com/photo-1507003211169-0a1dd7228f2d?auto=format&fit=crop&q=80&w=100" alt="User" className="w-full h-full object-cover" />
        </div>
        {title && <h1 className="text-xl font-extrabold tracking-tight font-headline">{title}</h1>}
      </div>
      <div className="flex items-center gap-4">
        {showSearch && <button className="text-on-surface-variant"><Search size={22} /></button>}
        <button className="text-primary"><BellRing size={22} /></button>
      </div>
    </div>
  </header>
);

const PetCard = ({ pet, onClick }: { pet: Pet, onClick: () => void }) => {
  const companionshipDays = useMemo(() => {
    const start = new Date(pet.arrivalDate);
    const now = new Date();
    const diffTime = Math.abs(now.getTime() - start.getTime());
    return Math.ceil(diffTime / (1000 * 60 * 60 * 24));
  }, [pet.arrivalDate]);

  return (
    <motion.div 
      whileTap={{ scale: 0.98 }}
      onClick={onClick}
      className="bg-surface-container-lowest rounded-xl p-5 shadow-[0_4px_40px_rgba(165,214,167,0.05)] cursor-pointer"
    >
      <div className="flex gap-4">
        <div className="w-24 h-24 rounded-lg overflow-hidden flex-shrink-0">
          <img src={pet.avatar} alt={pet.name} className="w-full h-full object-cover" />
        </div>
        <div className="flex-1 flex flex-col justify-between">
          <div>
            <div className="flex justify-between items-start">
              <h3 className="font-headline font-bold text-lg">{pet.name}</h3>
              <span className={`text-sm ${pet.gender === 'male' ? 'text-blue-400' : 'text-pink-400'}`}>
                {pet.gender === 'male' ? '♂' : '♀'}
              </span>
            </div>
            <p className="text-on-surface-variant text-sm mt-0.5">{pet.breed}</p>
          </div>
          <div className="mt-2">
            <span className="bg-primary-container/40 text-on-primary-container text-[10px] px-2 py-0.5 rounded-full font-bold">
              提醒：今日驱虫
            </span>
          </div>
        </div>
      </div>
      <div className="mt-4 flex justify-between items-center pt-4 border-t border-surface-container-low">
        <div className="flex flex-col">
          <span className="text-[10px] text-outline uppercase tracking-wider">生日</span>
          <span className="text-sm font-medium">{pet.birthday.replace(/-/g, '.')}</span>
        </div>
        <div className="flex flex-col items-end">
          <span className="text-[10px] text-outline uppercase tracking-wider">陪伴天数</span>
          <span className="text-sm font-bold text-primary">{companionshipDays}天</span>
        </div>
      </div>
    </motion.div>
  );
};

// --- Screens ---

const HomeScreen = ({ onPetClick }: { onPetClick: (p: Pet) => void }) => {
  return (
    <div className="pt-20 pb-32 px-6 max-w-lg mx-auto">
      <Header title="宠昵 PetAffinity" />
      
      <section className="mb-8 overflow-x-auto hide-scrollbar flex gap-5 py-2">
        {MOCK_PETS.map((pet) => (
          <div key={pet.id} className="flex flex-col items-center gap-2 flex-shrink-0">
            <div className="w-16 h-16 rounded-full p-1 border-2 border-primary">
              <div className="w-full h-full rounded-full overflow-hidden bg-primary-container">
                <img src={pet.avatar} alt={pet.name} className="w-full h-full object-cover" />
              </div>
            </div>
            <span className="text-xs font-bold text-primary">{pet.name}</span>
          </div>
        ))}
        <div className="flex flex-col items-center gap-2 flex-shrink-0">
          <div className="w-16 h-16 rounded-full border-2 border-dashed border-outline-variant flex items-center justify-center text-outline">
            <Plus size={24} />
          </div>
          <span className="text-xs font-medium text-on-surface-variant">添加</span>
        </div>
      </section>

      <div className="space-y-6">
        {MOCK_PETS.map((pet) => (
          <div key={pet.id}>
            <PetCard pet={pet} onClick={() => onPetClick(pet)} />
          </div>
        ))}
      </div>

      <button className="fixed bottom-28 right-6 w-14 h-14 bg-gradient-to-br from-primary to-primary-dim text-white rounded-full flex items-center justify-center shadow-lg active:scale-90 transition-transform z-40">
        <Plus size={32} />
      </button>
    </div>
  );
};

const LedgerScreen = () => {
  return (
    <div className="pt-20 pb-32 px-6 max-w-lg mx-auto">
      <Header title="宠物账本" />
      
      <section className="mb-8 p-8 bg-gradient-to-br from-primary to-primary-dim rounded-xl text-on-primary shadow-2xl relative overflow-hidden">
        <div className="absolute -right-10 -top-10 w-40 h-40 bg-primary-fixed-dim/20 rounded-full blur-3xl"></div>
        <div className="relative z-10">
          <div className="flex justify-between items-start mb-6">
            <div>
              <p className="text-on-primary/70 text-sm font-medium mb-1">本月总支出 (CNY)</p>
              <h1 className="text-4xl font-headline font-extrabold tracking-tight">¥3,280.50</h1>
            </div>
            <div className="bg-white/20 backdrop-blur-md px-3 py-1 rounded-full flex items-center gap-1">
              <TrendingUp size={14} />
              <span className="text-xs font-bold">12%</span>
            </div>
          </div>
          <div className="grid grid-cols-2 gap-4 pt-6 border-t border-white/10">
            <div>
              <p className="text-on-primary/60 text-[10px] uppercase tracking-wider mb-1">上月支出对比</p>
              <p className="text-lg font-headline font-bold">¥2,840.00</p>
            </div>
            <div>
              <p className="text-on-primary/60 text-[10px] uppercase tracking-wider mb-1">年度累计支出</p>
              <p className="text-lg font-headline font-bold">¥18,420.00</p>
            </div>
          </div>
        </div>
      </section>

      <section className="mb-8">
        <h2 className="font-headline font-bold text-lg mb-4">支出分类</h2>
        <div className="grid grid-cols-5 gap-3">
          {[
            { label: '食物', icon: Utensils, color: 'bg-orange-100 text-orange-600' },
            { label: '医疗', icon: Stethoscope, color: 'bg-red-100 text-red-600' },
            { label: '用品', icon: ShoppingBag, color: 'bg-blue-100 text-blue-600' },
            { label: '服务', icon: Sparkles, color: 'bg-purple-100 text-purple-600' },
            { label: '其他', icon: MoreHorizontal, color: 'bg-zinc-100 text-zinc-600' },
          ].map((cat) => (
            <div key={cat.label} className="flex flex-col items-center gap-2 p-3 bg-surface-container-lowest rounded-2xl cursor-pointer">
              <div className={`w-10 h-10 rounded-full flex items-center justify-center ${cat.color}`}>
                <cat.icon size={20} />
              </div>
              <span className="text-[10px] font-bold text-on-surface-variant">{cat.label}</span>
            </div>
          ))}
        </div>
      </section>

      <section>
        <h2 className="font-headline font-bold text-lg mb-4">最近账单</h2>
        <div className="space-y-6">
          <div>
            <p className="text-[10px] font-bold text-outline uppercase tracking-widest mb-3 px-2">今天 · 6月20日</p>
            <div className="space-y-3">
              {MOCK_EXPENSES.filter(e => e.date === '2024-06-20').map(expense => (
                <div key={expense.id} className="flex items-center justify-between p-4 bg-surface-container-lowest rounded-xl shadow-sm">
                  <div className="flex items-center gap-4">
                    <div className="w-12 h-12 rounded-xl bg-surface-container-low flex items-center justify-center text-primary">
                      {expense.category === 'food' ? <Utensils size={20} /> : <Sparkles size={20} />}
                    </div>
                    <div>
                      <p className="font-bold text-on-surface">{expense.title}</p>
                      <div className="flex items-center gap-2 text-xs text-on-surface-variant">
                        <span className="px-1.5 py-0.5 bg-secondary-container text-on-secondary-container rounded font-medium">
                          {MOCK_PETS.find(p => p.id === expense.petId)?.name}
                        </span>
                        <span>{expense.time}</span>
                      </div>
                    </div>
                  </div>
                  <p className="font-headline font-bold text-error">-¥{expense.amount.toFixed(2)}</p>
                </div>
              ))}
            </div>
          </div>
        </div>
      </section>
    </div>
  );
};

const DiaryScreen = () => {
  return (
    <div className="pt-20 pb-32 px-6 max-w-lg mx-auto">
      <Header title="宠物日记" />
      
      <div className="relative space-y-12 mt-8">
        <div className="absolute left-0 top-0 bottom-0 w-[1px] bg-outline-variant/20 ml-3"></div>
        
        {MOCK_DIARY.map((entry, idx) => (
          <section key={entry.id} className="relative">
            <div className="flex items-center mb-6">
              <div className={`w-6 h-6 rounded-full flex items-center justify-center z-10 border-4 border-surface ${idx === 0 ? 'bg-primary' : 'bg-surface-container-high'}`}>
                <div className={`w-1.5 h-1.5 rounded-full ${idx === 0 ? 'bg-white' : 'bg-outline-variant'}`}></div>
              </div>
              <h2 className={`ml-4 font-headline font-bold text-lg ${idx === 0 ? 'text-on-surface' : 'text-on-surface-variant'}`}>
                {idx === 0 ? '今天' : '昨天'}
              </h2>
            </div>

            <div className="ml-10 space-y-4">
              <div className="bg-surface-container-lowest rounded-xl p-5 shadow-sm border border-outline-variant/5">
                <div className="flex items-center justify-between mb-4">
                  <div className="flex items-center gap-2">
                    <span className="bg-tertiary-container text-on-tertiary-container text-[10px] px-2 py-0.5 rounded-full font-bold">
                      # {MOCK_PETS.find(p => p.id === entry.petId)?.name}
                    </span>
                    <div className="flex items-center text-on-surface-variant gap-1">
                      <MapPin size={12} />
                      <span className="text-[11px]">{entry.location}</span>
                    </div>
                  </div>
                  <span className="text-[10px] text-on-surface-variant font-medium">{entry.time}</span>
                </div>
                <p className="text-sm leading-relaxed text-on-surface mb-4">{entry.content}</p>
                
                <div className={`grid gap-2 rounded-xl overflow-hidden ${entry.images.length > 1 ? 'grid-cols-2 aspect-[4/3]' : 'aspect-video'}`}>
                  {entry.images.map((img, i) => (
                    <div key={i} className={entry.images.length === 3 && i === 0 ? 'row-span-2' : ''}>
                      <img src={img} alt="Moment" className="w-full h-full object-cover" />
                    </div>
                  ))}
                </div>
              </div>
            </div>
          </section>
        ))}
      </div>

      <button className="fixed bottom-28 right-6 w-14 h-14 bg-gradient-to-br from-primary to-primary-dim text-white rounded-full flex items-center justify-center shadow-lg z-40">
        <Camera size={28} />
      </button>
    </div>
  );
};

const RemindersScreen = () => {
  return (
    <div className="pt-20 pb-32 px-6 max-w-lg mx-auto">
      <Header title="宠物提醒" />
      
      <section className="grid grid-cols-2 gap-4 mb-8">
        <div className="bg-primary-container p-6 rounded-xl flex flex-col justify-between aspect-square">
          <div>
            <Bell size={32} className="text-on-primary-container mb-2" />
            <p className="text-on-primary-container/80 text-sm font-medium">今日待办</p>
          </div>
          <p className="text-on-primary-container font-headline font-bold text-5xl">05</p>
        </div>
        <div className="flex flex-col gap-4">
          <div className="bg-surface-container-lowest p-5 rounded-xl flex-1 flex flex-col justify-center">
            <p className="text-on-surface-variant text-xs mb-1">已完成</p>
            <div className="flex items-baseline gap-2">
              <span className="text-2xl font-bold font-headline">12</span>
              <span className="text-green-600 text-xs font-semibold">+3 今日</span>
            </div>
          </div>
          <div className="bg-tertiary-container p-5 rounded-xl flex-1 flex flex-col justify-center">
            <p className="text-on-tertiary-container text-xs mb-1">任务进度</p>
            <div className="w-full h-2 bg-white/40 rounded-full overflow-hidden">
              <div className="w-[70%] h-full bg-tertiary rounded-full"></div>
            </div>
            <p className="text-on-tertiary-container text-[10px] mt-2 font-medium">还剩 2 个关键提醒</p>
          </div>
        </div>
      </section>

      <div className="space-y-6">
        <h2 className="font-headline font-bold text-xl">待办事项</h2>
        {MOCK_REMINDERS.map(reminder => (
          <div key={reminder.id} className={`bg-surface-container-lowest p-5 rounded-xl border-l-4 ${reminder.isCompleted ? 'opacity-60 grayscale' : reminder.priority === 'high' ? 'border-error' : 'border-primary'}`}>
            <div className="flex justify-between items-start mb-4">
              <div className="flex gap-4">
                <div className="w-12 h-12 rounded-lg bg-surface-container-low flex items-center justify-center text-primary">
                  {reminder.type === 'deworm' ? <Stethoscope size={20} /> : <Utensils size={20} />}
                </div>
                <div>
                  <h4 className={`font-bold ${reminder.isCompleted ? 'line-through' : ''}`}>{reminder.title}</h4>
                  <div className="flex items-center gap-2 mt-1">
                    <div className="w-5 h-5 rounded-full overflow-hidden">
                      <img src={MOCK_PETS.find(p => p.id === reminder.petId)?.avatar} alt="Pet" className="w-full h-full object-cover" />
                    </div>
                    <span className="text-xs text-on-surface-variant font-medium">{MOCK_PETS.find(p => p.id === reminder.petId)?.name}</span>
                  </div>
                </div>
              </div>
              <div className="text-right">
                <p className="text-sm font-bold">{reminder.time}</p>
                {!reminder.isCompleted && (
                  <span className={`inline-block px-2 py-0.5 rounded-full text-[10px] font-bold mt-1 uppercase ${reminder.priority === 'high' ? 'bg-error-container/20 text-error' : 'bg-surface-container-high text-on-surface-variant'}`}>
                    {reminder.priority === 'high' ? '紧急' : '常规'}
                  </span>
                )}
              </div>
            </div>
            {!reminder.isCompleted && (
              <div className="flex gap-2">
                <button className="flex-1 bg-primary text-white py-2.5 rounded-lg text-sm font-bold">标记已完成</button>
                <button className="px-4 bg-surface-container-high text-on-surface py-2.5 rounded-lg"><History size={18} /></button>
              </div>
            )}
          </div>
        ))}
      </div>
    </div>
  );
};

const DetailScreen = ({ pet, onBack }: { pet: Pet, onBack: () => void }) => {
  return (
    <div className="pt-20 pb-32 px-6 max-w-lg mx-auto">
      <header className="fixed top-0 left-0 right-0 glass z-50 h-16 px-6">
        <div className="max-w-lg mx-auto h-full flex justify-between items-center">
          <button onClick={onBack} className="w-10 h-10 flex items-center justify-center rounded-full bg-surface-container-low">
            <ArrowLeft size={20} />
          </button>
          <h1 className="font-headline font-bold text-lg">宠物详情</h1>
          <button className="w-10 h-10 flex items-center justify-center rounded-full bg-surface-container-low">
            <Share2 size={20} />
          </button>
        </div>
      </header>

      <section className="relative mb-12 flex flex-col items-center">
        <div className="relative w-48 h-48 mb-6">
          <div className="absolute inset-0 bg-primary-fixed-dim organic-shape rotate-12 opacity-50"></div>
          <img src={pet.avatar} alt={pet.name} className="w-full h-full object-cover organic-shape relative z-10 shadow-2xl border-4 border-white" />
        </div>
        <div className="text-center">
          <h2 className="font-headline text-4xl font-extrabold tracking-tight mb-2">{pet.name}</h2>
          <div className="flex items-center gap-3 justify-center">
            <span className="bg-primary-container text-on-primary-container px-4 py-1 rounded-full text-xs font-semibold">{pet.breed}</span>
            <span className="bg-surface-container-high text-on-surface-variant px-4 py-1 rounded-full text-xs font-semibold">2 岁 4 个月</span>
          </div>
        </div>
      </section>

      <section className="space-y-6 mb-12">
        <div className="flex items-center justify-between">
          <h3 className="font-headline text-xl font-bold">健康档案</h3>
          <span className="text-primary text-sm font-medium">查看全部报告</span>
        </div>
        <div className="grid grid-cols-2 gap-4">
          <div className="col-span-2 bg-surface-container-lowest p-6 rounded-xl shadow-sm relative overflow-hidden">
            <div className="flex justify-between items-start mb-4">
              <div>
                <p className="text-on-surface-variant text-xs mb-1">当前体重</p>
                <p className="text-2xl font-bold font-headline">{pet.weight} <span className="text-sm font-normal text-on-surface-variant">kg</span></p>
              </div>
              <div className="bg-primary-container/30 p-2 rounded-lg text-primary">
                <Activity size={24} />
              </div>
            </div>
            <div className="h-24 w-full mt-4 bg-primary-container/10 rounded-lg flex items-end p-2 gap-1">
              {[40, 45, 42, 50, 55, 60, 65, 70, 68, 75].map((h, i) => (
                <div key={i} className="flex-1 bg-primary rounded-t-sm" style={{ height: `${h}%` }}></div>
              ))}
            </div>
            <p className="text-[10px] text-on-surface-variant/60 mt-2 text-right">过去 6 个月趋势</p>
          </div>
          <div className="bg-surface-container-low p-6 rounded-xl">
            <div className="w-10 h-10 rounded-full bg-white flex items-center justify-center mb-3 text-tertiary">
              <Stethoscope size={20} />
            </div>
            <p className="text-xs text-on-surface-variant mb-1">绝育状态</p>
            <p className="font-bold">{pet.isNeutered ? '已绝育' : '未绝育'}</p>
          </div>
          <div className="bg-surface-container-low p-6 rounded-xl">
            <div className="w-10 h-10 rounded-full bg-white flex items-center justify-center mb-3 text-primary">
              <History size={20} />
            </div>
            <p className="text-xs text-on-surface-variant mb-1">过往病史</p>
            <p className="font-bold">{pet.medicalHistory}</p>
          </div>
        </div>
        <div className="bg-surface-container-low p-6 rounded-xl">
          <p className="text-xs text-on-surface-variant mb-2">档案描述</p>
          <p className="text-sm leading-relaxed">{pet.description}</p>
        </div>
      </section>

      <section className="space-y-4">
        <button className="w-full py-4 rounded-xl bg-primary text-white font-bold flex items-center justify-center gap-2 shadow-lg active:scale-95 transition-transform">
          <Edit3 size={18} /> 修改信息
        </button>
        <button className="w-full py-4 rounded-xl bg-surface-container-highest text-error font-bold flex items-center justify-center gap-2 active:scale-95 transition-transform">
          <Trash2 size={18} /> 删除宠物档案
        </button>
      </section>
    </div>
  );
};

// --- Main App ---

export default function App() {
  const [currentScreen, setCurrentScreen] = useState<Screen>('home');
  const [selectedPet, setSelectedPet] = useState<Pet | null>(null);

  const handlePetClick = (pet: Pet) => {
    setSelectedPet(pet);
    setCurrentScreen('detail');
  };

  const renderScreen = () => {
    switch (currentScreen) {
      case 'home': return <HomeScreen onPetClick={handlePetClick} />;
      case 'ledger': return <LedgerScreen />;
      case 'diary': return <DiaryScreen />;
      case 'reminders': return <RemindersScreen />;
      case 'detail': return selectedPet ? <DetailScreen pet={selectedPet} onBack={() => setCurrentScreen('home')} /> : <HomeScreen onPetClick={handlePetClick} />;
      default: return <HomeScreen onPetClick={handlePetClick} />;
    }
  };

  return (
    <div className="min-h-screen bg-surface">
      <AnimatePresence mode="wait">
        <motion.div
          key={currentScreen}
          initial={{ opacity: 0, y: 10 }}
          animate={{ opacity: 1, y: 0 }}
          exit={{ opacity: 0, y: -10 }}
          transition={{ duration: 0.2 }}
        >
          {renderScreen()}
        </motion.div>
      </AnimatePresence>
      <BottomNav current={currentScreen} setScreen={setCurrentScreen} />
    </div>
  );
}
